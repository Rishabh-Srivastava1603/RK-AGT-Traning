page 60149 "Weather Search Request Page"
{
    PageType = StandardDialog;
    Caption = 'Search & Fetch City Weather';
    UsageCategory = Tasks;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(Selection)
            {
                Caption = 'Select City or Enter Coordinates';

                field(SelectedLocationCode; SelectedLocationCode)
                {
                    ApplicationArea = All;
                    Caption = 'City / Location Code';
                    ToolTip = 'Select an existing location or enter a new location code.';

                    trigger OnValidate()
                    begin
                        LoadLocationDetails();
                        CurrPage.Update(false);
                    end;

                    trigger OnLookup(var Text: Text): Boolean
                    var
                        WeatherLocationList: Page "Weather Location List";
                        WeatherLoc: Record "Weather Location";
                    begin
                        WeatherLocationList.LookupMode(true);
                        if WeatherLocationList.RunModal() = Action::LookupOK then begin
                            WeatherLocationList.GetRecord(WeatherLoc);
                            SelectedLocationCode := WeatherLoc."Location Code";
                            LoadLocationDetails();
                            CurrPage.Update(false);
                            Text := SelectedLocationCode;
                            exit(true);
                        end;

                        exit(false);
                    end;
                }
                field(InputLocationName; InputLocationName)
                {
                    ApplicationArea = All;
                    Caption = 'City Name';
                    Editable = true;
                    ToolTip = 'Displays the city name.';
                }
                field(InputLatitude; InputLatitude)
                {
                    ApplicationArea = All;
                    Caption = 'Latitude';
                    DecimalPlaces = 2 : 6;
                    ToolTip = 'Latitude coordinate for Open-Meteo.';
                }
                field(InputLongitude; InputLongitude)
                {
                    ApplicationArea = All;
                    Caption = 'Longitude';
                    DecimalPlaces = 2 : 6;
                    ToolTip = 'Longitude coordinate for Open-Meteo.';
                }
                field(InputTimeZone; InputTimeZone)
                {
                    ApplicationArea = All;
                    Caption = 'Time Zone';
                    ToolTip = 'Time zone for the location, for example Asia/Kolkata.';
                }
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        WeatherLoc: Record "Weather Location";
        WeatherMgt: Codeunit "Weather Management";
    begin
        // If the user clicks OK, run the API call
        if CloseAction = Action::OK then begin
            if SelectedLocationCode = '' then
                Error('Enter or select a location code.');
            if InputLocationName = '' then
                Error('Enter the city name for location code %1.', SelectedLocationCode);
            if (InputLatitude < -90) or (InputLatitude > 90) then
                Error('Latitude must be between -90 and 90 degrees.');
            if (InputLongitude < -180) or (InputLongitude > 180) then
                Error('Longitude must be between -180 and 180 degrees.');

            WeatherLoc.Reset();
            WeatherLoc.SetRange("Location Code", SelectedLocationCode);
            WeatherLoc.Init();
            WeatherLoc.Validate("Location Code", SelectedLocationCode);
            WeatherLoc.Validate("Location Name", InputLocationName);
            WeatherLoc.Validate(Latitude, InputLatitude);
            WeatherLoc.Validate(Longitude, InputLongitude);
            WeatherLoc.Validate("Time Zone", InputTimeZone);

            WeatherMgt.FetchWeatherForLocation(WeatherLoc);
        end;
    end;

    var
        SelectedLocationCode: Code[20];
        InputLocationName: Text[100];
        InputLatitude: Decimal;
        InputLongitude: Decimal;
        InputTimeZone: Text[50];

    procedure SetInitialLocation(WeatherLocation: Record "Weather Location")
    begin
        SelectedLocationCode := WeatherLocation."Location Code";
        InputLocationName := WeatherLocation."Location Name";
        InputLatitude := WeatherLocation.Latitude;
        InputLongitude := WeatherLocation.Longitude;
        InputTimeZone := WeatherLocation."Time Zone";
    end;

    local procedure LoadLocationDetails()
    var
        WeatherLoc: Record "Weather Location";
    begin
        if WeatherLoc.Get(SelectedLocationCode) then begin
            InputLocationName := WeatherLoc."Location Name";
            InputLatitude := WeatherLoc.Latitude;
            InputLongitude := WeatherLoc.Longitude;
            InputTimeZone := WeatherLoc."Time Zone";
        end else begin
            Clear(InputLocationName);
            Clear(InputLatitude);
            Clear(InputLongitude);
            Clear(InputTimeZone);
        end;
    end;
}