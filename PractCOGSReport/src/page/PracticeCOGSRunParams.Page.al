page 60101 "Practice COGS Run Params"
{
    Caption = 'COGS Report Parameters';
    PageType = StandardDialog;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(Parameters)
            {
                Caption = 'Reporting Period';

                field(StartDateField; StartDate)
                {
                    ApplicationArea = All;
                    Caption = 'Report Start Date';
                    ToolTip = 'Specifies the inclusive start posting date for the COGS calculation.';
                }
                field(EndDateField; EndDate)
                {
                    ApplicationArea = All;
                    Caption = 'Report End Date';
                    ToolTip = 'Specifies the inclusive end posting date for the COGS calculation.';
                }
            }
        }
    }

    var
        StartDate: Date;
        EndDate: Date;

    trigger OnOpenPage()
    begin
        if EndDate = 0D then
            EndDate := WorkDate();
        if StartDate = 0D then
            StartDate := Dmy2Date(1, 11, 2025);
    end;

    procedure GetDates(var OutStartDate: Date; var OutEndDate: Date)
    begin
        OutStartDate := StartDate;
        OutEndDate := EndDate;
    end;
}
