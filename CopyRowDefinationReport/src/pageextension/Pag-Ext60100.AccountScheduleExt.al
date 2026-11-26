namespace CopyRowDefinationReport;

using Microsoft.Finance.FinancialReports;

pageextension 60100 "Account Schedule Ext" extends "Account Schedule"
{
    actions
    {
        addlast(processing)
        {
            action(CopyRowDefinition)
            {
                ApplicationArea = All;
                Caption = 'Copy Row Definition';
                ToolTip = 'Copy lines from another Row Definition into this one.';
                Image = Copy;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                PromotedOnly = true;

                trigger OnAction()
                var
                    CopyRowDefReport: Report "Copy Row Definition";
                    CurrentSched: Code[10];
                begin
                    // Get the current Schedule Name from the page filter or record
                    CurrentSched := Rec.GetRangeMin("Schedule Name");
                    if CurrentSched = '' then
                        CurrentSched := Rec."Schedule Name";

                    CopyRowDefReport.SetTargetRowDef(CurrentSched);
                    CopyRowDefReport.RunModal();

                    // Refresh page so all copied lines appear instantly
                    CurrPage.Update(false);
                end;
            }
        }
    }
}