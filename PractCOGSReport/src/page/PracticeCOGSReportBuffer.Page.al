page 60100 "Practice COGS Report Buffer"
{
    Caption = 'Practice COGS Report Buffer';
    PageType = List;
    SourceTable = "Practice COGS Report Buffer";
    ApplicationArea = All;
    UsageCategory = Lists;
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("Entry No."; Rec."Entry No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the unique entry number for the COGS buffer row.';
                }
                field(Category; Rec.Category)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the current reporting category of the item.';
                }
                field("Item No."; Rec."Item No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the item number.';
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the current item description.';
                }
                field("Each Cost"; Rec."Each Cost")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the calculated cost per reporting piece.';
                }
                field("Eaches Count"; Rec."Eaches Count")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the total number of reporting pieces sold.';
                }
                field("Eaches Cost"; Rec."Eaches Cost")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the total calculated cost of reporting pieces sold.';
                }
                field("Total Sales"; Rec."Total Sales")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the sum of posted sales invoice line amounts.';
                }
                field("Gross Profit"; Rec."Gross Profit")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the gross profit (Total Sales minus Eaches Cost).';
                }
                field("Gross Margin"; Rec."Gross Margin")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the gross margin percentage points.';
                }
                field("Report Start Date"; Rec."Report Start Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the first date of the report period.';
                }
                field("Report End Date"; Rec."Report End Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the last date of the report period.';
                }
                field("Last Calculated At"; Rec."Last Calculated At")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies when the COGS report run completed.';
                }
                field("Report Run ID"; Rec."Report Run ID")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the unique GUID shared by all rows of this report run.';
                }
                field("Expected Record Count"; Rec."Expected Record Count")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the expected total number of rows produced in this report run.';
                }
                field("Cost Available"; Rec."Cost Available")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether piece conversion and cost calculation succeeded for this item.';
                }
                field(SystemId; Rec.SystemId)
                {
                    ApplicationArea = All;
                    Caption = 'SystemId';
                    ToolTip = 'Specifies the built-in system GUID for the record.';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(GenerateReport)
            {
                ApplicationArea = All;
                Caption = 'Generate COGS Report';
                Image = CalculateCost;
                ToolTip = 'Calculates and replaces the COGS report buffer for the selected reporting period.';

                trigger OnAction()
                var
                    COGSManagement: Codeunit "Practice COGS Management";
                    RunParamsPage: Page "Practice COGS Run Params";
                    StartDate: Date;
                    EndDate: Date;
                    CompletedMsg: Label 'COGS report calculation completed successfully.';
                begin
                    if RunParamsPage.RunModal() <> Action::OK then
                        exit;

                    RunParamsPage.GetDates(StartDate, EndDate);
                    COGSManagement.GenerateCOGSReport(StartDate, EndDate);
                    CurrPage.Update(false);
                    Message(CompletedMsg);
                end;
            }
        }
        area(Promoted)
        {
            group(Category_Process)
            {
                Caption = 'Process';

                actionref(GenerateReport_Promoted; GenerateReport)
                {
                }
            }
        }
    }
}
