namespace CopyRowDefinationReport;

using Microsoft.Finance.FinancialReports;

report 60100 "Copy Row Definition"
{
    Caption = 'Copy Row Definition';
    ProcessingOnly = true;
    UsageCategory = Tasks;
    ApplicationArea = All;

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Options)
                {
                    Caption = 'Copy Options';

                    field(SourceRowDefField; SourceRowDef)
                    {
                        ApplicationArea = All;
                        Caption = 'Source Row Definition';
                        ToolTip = 'Specifies the Row Definition from which lines will be copied.';
                        TableRelation = "Acc. Schedule Name".Name;

                        trigger OnValidate()
                        begin
                            if SourceRowDef = TargetRowDef then
                                Error(SameRowDefErr);
                        end;
                    }
                    field(TargetRowDefField; TargetRowDef)
                    {
                        ApplicationArea = All;
                        Caption = 'Target Row Definition';
                        ToolTip = 'Specifies the Row Definition to which lines will be copied.';
                        TableRelation = "Acc. Schedule Name".Name;

                        trigger OnValidate()
                        begin
                            if SourceRowDef = TargetRowDef then
                                Error(SameRowDefErr);
                        end;
                    }
                    field(CopyModeField; CopyMode)
                    {
                        ApplicationArea = All;
                        Caption = 'Copy Mode';
                        ToolTip = 'Choose Replace to delete existing target lines before copying, or Append to add after existing lines.';
                        OptionCaption = 'Replace Existing Lines,Append to Existing Lines';
                    }
                }
            }
        }
    }

    trigger OnPreReport()
    begin
        ValidateInputs();
        CopyRowDefinitionLines();
    end;

    var
        SourceRowDef: Code[10];
        TargetRowDef: Code[10];
        CopyMode: Option Replace,Append;
        LinesCopiedCount: Integer;

        SourceBlankErr: Label 'Please select a Source Row Definition.';
        TargetBlankErr: Label 'Please select a Target Row Definition.';
        SameRowDefErr: Label 'Source and Target Row Definitions cannot be the same.';
        SourceNoLinesErr: Label 'Source Row Definition %1 has no lines to copy.', Comment = '%1 = Source Row Definition Name';
        ConfirmReplaceQst: Label 'Target Row Definition %1 already contains lines. Do you want to replace them?', Comment = '%1 = Target Row Definition Name';
        SuccessMsg: Label '%1 line(s) were successfully copied from %2 to %3.', Comment = '%1 = Count, %2 = Source, %3 = Target';

    local procedure ValidateInputs()
    var
        SourceLines: Record "Acc. Schedule Line";
        TargetLines: Record "Acc. Schedule Line";
    begin
        if SourceRowDef = '' then
            Error(SourceBlankErr);

        if TargetRowDef = '' then
            Error(TargetBlankErr);

        if SourceRowDef = TargetRowDef then
            Error(SameRowDefErr);

        SourceLines.SetRange("Schedule Name", SourceRowDef);
        if SourceLines.IsEmpty() then
            Error(SourceNoLinesErr, SourceRowDef);

        if CopyMode = CopyMode::Replace then begin
            TargetLines.SetRange("Schedule Name", TargetRowDef);
            if not TargetLines.IsEmpty() then
                if not Confirm(ConfirmReplaceQst, false, TargetRowDef) then
                    Error('');
        end;
    end;

    local procedure CopyRowDefinitionLines()
    var
        SourceLine: Record "Acc. Schedule Line";
        TargetLine: Record "Acc. Schedule Line";
        NextLineNo: Integer;
    begin
        // If Replace mode, clear target lines first
        if CopyMode = CopyMode::Replace then begin
            TargetLine.SetRange("Schedule Name", TargetRowDef);
            TargetLine.DeleteAll(true);
            NextLineNo := 0;
        end else begin
            // In Append mode, find the last Line No. in the target
            TargetLine.SetRange("Schedule Name", TargetRowDef);
            if TargetLine.FindLast() then
                NextLineNo := TargetLine."Line No."
            else
                NextLineNo := 0;
        end;

        SourceLine.SetRange("Schedule Name", SourceRowDef);
        if SourceLine.FindSet() then
            repeat
                NextLineNo += 10000;

                // Transfer the entire record buffer directly
                TargetLine := SourceLine;
                TargetLine."Schedule Name" := TargetRowDef;
                TargetLine."Line No." := NextLineNo;

                // CRITICAL: Insert(false) bypasses OnValidate triggers and table relations,
                // ensuring Totaling Type and Totaling (Account Category) are copied 100% intact!
                TargetLine.Insert(false);

                LinesCopiedCount += 1;
            until SourceLine.Next() = 0;

        Message(SuccessMsg, LinesCopiedCount, SourceRowDef, TargetRowDef);
    end;

    procedure SetTargetRowDef(NewTarget: Code[10])
    begin
        TargetRowDef := NewTarget;
    end;
}