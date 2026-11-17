page 60141 "NASA APOD Date Selection"
{
    PageType = StandardDialog;
    Caption = 'Select APOD Date';

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(SelectedDate; SelectedDate)
                {
                    ApplicationArea = All;
                    Caption = 'Date';
                    ToolTip = 'Select the date for the NASA Astronomy Picture of the Day.';
                }
            }
        }
    }

    var
        SelectedDate: Date;

    procedure SetSelectedDate(NewSelectedDate: Date)
    begin
        SelectedDate := NewSelectedDate;
    end;

    procedure GetSelectedDate(): Date
    begin
        exit(SelectedDate);
    end;
}
