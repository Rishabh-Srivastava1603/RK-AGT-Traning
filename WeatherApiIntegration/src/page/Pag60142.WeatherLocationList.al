page 60142 "Weather Location List"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "Weather Location";
    Caption = 'RWeather Location List';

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
                field("Location Name"; Rec."Location Name")
                {
                    ApplicationArea = All;
                }
                field(Latitude; Rec.Latitude)
                {
                    ApplicationArea = All;
                }
                field(Longitude; Rec.Longitude)
                {
                    ApplicationArea = All;
                }
                field("Time Zone"; Rec."Time Zone")
                {
                    ApplicationArea = All;
                }
                field("Last Updated At"; Rec."Last Updated At")
                {
                    ApplicationArea = All;
                }
            }

        }

    }

    actions
    {
        area(Processing)
        {
            action(FetchWeatherDialog)
            {
                Caption = 'Fetch Weather';

                trigger OnAction()
                var
                    DialogPage: Page "Weather Search Request Page";
                begin
                    if Rec."Location Code" <> '' then
                        DialogPage.SetInitialLocation(Rec);
                    DialogPage.RunModal();
                    CurrPage.Update(false);
                end;
            }
        }
    }
}
