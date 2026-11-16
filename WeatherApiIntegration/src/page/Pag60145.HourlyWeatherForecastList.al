page 60145 "Hourly Weather Forecast List"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "Hourly Weather Forecast";
    Caption = 'RHourly Weather Forecast List';

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Entry No."; Rec."Entry No.")
                {
                    ApplicationArea = All;
                }
                field("Location Code"; Rec."Location Code")
                {
                    ApplicationArea = All;
                }
                field("Forecast Date Time"; Rec."Forecast Date Time")
                {
                    ApplicationArea = All;
                }
                field(Temperature; Rec.Temperature)
                {
                    ApplicationArea = All;
                }
                field("Relative Humidity"; Rec."Relative Humidity")
                {
                    ApplicationArea = All;
                }
                field("Precipitation Probability"; Rec."Precipitation Probability")
                {
                    ApplicationArea = All;
                }
                field("Wind Speed"; Rec."Wind Speed")
                {
                    ApplicationArea = All;
                }
                field("Imported At"; Rec."Imported At")
                {
                    ApplicationArea = All;
                }
            }
        }
    }
}
