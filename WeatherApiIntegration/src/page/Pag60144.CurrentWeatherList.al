page 60144 "Current Weather List"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "Current Weather";
    Caption = 'RCurrent Weather List';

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
                field("Weather Date Time"; Rec."Weather Date Time")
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
