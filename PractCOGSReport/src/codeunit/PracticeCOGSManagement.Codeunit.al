codeunit 60100 "Practice COGS Management"
{
    Permissions = tabledata "Practice COGS Report Buffer" = rimd;

    trigger OnRun()
    var
        StartDate: Date;
        EndDate: Date;
    begin
        EndDate := WorkDate();
        StartDate := Dmy2Date(1, 11, 2025);
        GenerateCOGSReport(StartDate, EndDate);
    end;

    procedure GenerateCOGSReport(StartDate: Date; EndDate: Date)
    var
        SalesInvoiceLine: Record "Sales Invoice Line";
        TempBuffer: Record "Practice COGS Report Buffer" temporary;
        COGSBuffer: Record "Practice COGS Report Buffer";
        NextTempEntryNo: Integer;
        RecordCount: Integer;
        RunId: Guid;
        CalculatedAt: DateTime;
        InvalidDateRangeErr: Label 'Start Date (%1) and End Date (%2) must be valid and Start Date must be on or before End Date.', Comment = '%1 = Start Date, %2 = End Date';
        NoRecordsFoundErr: Label 'No eligible COGS records were found for the period %1 to %2. The existing buffer was not modified.', Comment = '%1 = Start Date, %2 = End Date';
    begin
        if (StartDate = 0D) or (EndDate = 0D) or (StartDate > EndDate) then
            Error(InvalidDateRangeErr, StartDate, EndDate);

        SalesInvoiceLine.SetRange(Type, SalesInvoiceLine.Type::Item);
        SalesInvoiceLine.SetRange("Posting Date", StartDate, EndDate);

        NextTempEntryNo := 0;
        if SalesInvoiceLine.FindSet() then
            repeat
                ProcessInvoiceLine(SalesInvoiceLine, TempBuffer, NextTempEntryNo);
            until SalesInvoiceLine.Next() = 0;

        TempBuffer.Reset();
        RecordCount := TempBuffer.Count();
        if RecordCount = 0 then
            Error(NoRecordsFoundErr, StartDate, EndDate);

        RunId := CreateGuid();
        CalculatedAt := CurrentDateTime();
        FinalizeTemporaryBuffer(TempBuffer, StartDate, EndDate, RunId, CalculatedAt, RecordCount);

        ReplacePermanentBuffer(TempBuffer, COGSBuffer);
    end;

    local procedure ProcessInvoiceLine(SalesInvoiceLine: Record "Sales Invoice Line"; var TempBuffer: Record "Practice COGS Report Buffer" temporary; var NextTempEntryNo: Integer)
    var
        SalesInvoiceHeader: Record "Sales Invoice Header";
        Customer: Record Customer;
        SalespersonPurchaser: Record "Salesperson/Purchaser";
        Item: Record Item;
        ReportingCategory: Text[100];
        Pieces: Decimal;
        CostAvailable: Boolean;
        EachCost: Decimal;
        LineEachesCount: Decimal;
        LineEachesCost: Decimal;
        LineTotalSales: Decimal;
        LineGrossProfit: Decimal;
        MissingItemErr: Label 'Item %1 referenced on posted Sales Invoice %2 does not exist. Investigate missing items rather than treating them as zero cost.', Comment = '%1 = Item No., %2 = Document No.';
    begin
        if not SalesInvoiceHeader.Get(SalesInvoiceLine."Document No.") then
            exit;

        if (SalesInvoiceHeader."Sell-to Customer No." = '') or (not Customer.Get(SalesInvoiceHeader."Sell-to Customer No.")) then
            exit;

        if (SalesInvoiceHeader."Salesperson Code" = '') or (not SalespersonPurchaser.Get(SalesInvoiceHeader."Salesperson Code")) then
            exit;

        if not Item.Get(SalesInvoiceLine."No.") then
            Error(MissingItemErr, SalesInvoiceLine."No.", SalesInvoiceLine."Document No.");

        ReportingCategory := GetReportingCategory(Item);
        CostAvailable := GetPieces(Item, Pieces);

        LineTotalSales := SalesInvoiceLine.Amount;
        if CostAvailable then begin
            EachCost := Round(Item."Unit Cost" / Pieces, 0.0001);
            LineEachesCount := SalesInvoiceLine."Quantity (Base)" * Pieces;
            LineEachesCost := LineEachesCount * EachCost;
            LineGrossProfit := LineTotalSales - LineEachesCost;
        end else begin
            EachCost := 0;
            LineEachesCount := 0;
            LineEachesCost := 0;
            LineGrossProfit := 0;
        end;

        AccumulateTempBuffer(
            TempBuffer,
            NextTempEntryNo,
            ReportingCategory,
            Item."No.",
            Item.Description,
            EachCost,
            CostAvailable,
            LineEachesCount,
            LineEachesCost,
            LineTotalSales,
            LineGrossProfit);
    end;

    local procedure GetReportingCategory(Item: Record Item): Text[100]
    begin
        // Note: If the sandbox uses a dedicated custom reporting category field on Item,
        // replace Item."Item Category Code" below with that field.
        if Item."Item Category Code" = '' then
            exit('None Defined');

        exit(Item."Item Category Code");
    end;

    procedure GetPieces(Item: Record Item; var Pieces: Decimal): Boolean
    var
        ItemUnitOfMeasure: Record "Item Unit of Measure";
        UomCode: Code[10];
        NumText: Text;
        ParsedPieces: Integer;
    begin
        Pieces := 0;

        if Item."Base Unit of Measure" = '' then
            exit(false);

        if not ItemUnitOfMeasure.Get(Item."No.", Item."Base Unit of Measure") then
            exit(false);

        if ItemUnitOfMeasure."Qty. per Unit of Measure" <> 1 then
            exit(false);

        UomCode := UpperCase(DelChr(Item."Base Unit of Measure", '<>', ' '));
        if (UomCode = 'EA') or (UomCode = 'SET') or (UomCode = 'PCS') then begin
            Pieces := 1;
            exit(true);
        end;

        if (StrLen(UomCode) >= 2) and (UomCode[StrLen(UomCode)] = 'P') then begin
            NumText := CopyStr(UomCode, 1, StrLen(UomCode) - 1);
            if not IsDigitsOnly(NumText) then
                exit(false);

            if not Evaluate(ParsedPieces, NumText) then
                exit(false);

            if ParsedPieces <= 0 then
                exit(false);

            Pieces := ParsedPieces;
            exit(true);
        end;

        exit(false);
    end;

    local procedure IsDigitsOnly(InputText: Text): Boolean
    var
        i: Integer;
    begin
        if InputText = '' then
            exit(false);

        for i := 1 to StrLen(InputText) do
            if (InputText[i] < '0') or (InputText[i] > '9') then
                exit(false);

        exit(true);
    end;

    local procedure AccumulateTempBuffer(
        var TempBuffer: Record "Practice COGS Report Buffer" temporary;
        var NextTempEntryNo: Integer;
        ReportingCategory: Text[100];
        ItemNo: Code[20];
        ItemDescription: Text[100];
        EachCost: Decimal;
        CostAvailable: Boolean;
        LineEachesCount: Decimal;
        LineEachesCost: Decimal;
        LineTotalSales: Decimal;
        LineGrossProfit: Decimal)
    begin
        TempBuffer.Reset();
        TempBuffer.SetRange(Category, ReportingCategory);
        TempBuffer.SetRange("Item No.", ItemNo);
        TempBuffer.SetRange(Description, ItemDescription);
        TempBuffer.SetRange("Each Cost", EachCost);
        TempBuffer.SetRange("Cost Available", CostAvailable);

        if TempBuffer.FindFirst() then begin
            TempBuffer."Eaches Count" += LineEachesCount;
            TempBuffer."Eaches Cost" += LineEachesCost;
            TempBuffer."Total Sales" += LineTotalSales;
            TempBuffer."Gross Profit" += LineGrossProfit;
            TempBuffer.Modify();
        end else begin
            NextTempEntryNo += 1;
            TempBuffer.Init();
            TempBuffer."Entry No." := NextTempEntryNo;
            TempBuffer.Category := ReportingCategory;
            TempBuffer."Item No." := ItemNo;
            TempBuffer.Description := ItemDescription;
            TempBuffer."Each Cost" := EachCost;
            TempBuffer."Eaches Count" := LineEachesCount;
            TempBuffer."Eaches Cost" := LineEachesCost;
            TempBuffer."Total Sales" := LineTotalSales;
            TempBuffer."Gross Profit" := LineGrossProfit;
            TempBuffer."Cost Available" := CostAvailable;
            TempBuffer.Insert();
        end;
    end;

    local procedure FinalizeTemporaryBuffer(
        var TempBuffer: Record "Practice COGS Report Buffer" temporary;
        StartDate: Date;
        EndDate: Date;
        RunId: Guid;
        CalculatedAt: DateTime;
        RecordCount: Integer)
    begin
        TempBuffer.Reset();
        if TempBuffer.FindSet() then
            repeat
                if TempBuffer."Cost Available" and (TempBuffer."Total Sales" <> 0) then
                    TempBuffer."Gross Margin" := 100 * TempBuffer."Gross Profit" / TempBuffer."Total Sales"
                else
                    TempBuffer."Gross Margin" := 0;

                TempBuffer."Report Start Date" := StartDate;
                TempBuffer."Report End Date" := EndDate;
                TempBuffer."Last Calculated At" := CalculatedAt;
                TempBuffer."Report Run ID" := RunId;
                TempBuffer."Expected Record Count" := RecordCount;
                TempBuffer.Modify();
            until TempBuffer.Next() = 0;
    end;

    local procedure ReplacePermanentBuffer(var TempBuffer: Record "Practice COGS Report Buffer" temporary; var COGSBuffer: Record "Practice COGS Report Buffer")
    begin
        COGSBuffer.Reset();
        COGSBuffer.DeleteAll();

        TempBuffer.Reset();
        if TempBuffer.FindSet() then
            repeat
                COGSBuffer.Init();
                COGSBuffer.TransferFields(TempBuffer, false);
                COGSBuffer."Entry No." := 0;
                COGSBuffer.Insert(true);
            until TempBuffer.Next() = 0;
    end;
}
