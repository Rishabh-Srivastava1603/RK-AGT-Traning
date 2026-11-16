table 60143 "Hourly Weather Forecast"
{
    DataClassification = CustomerContent;
    Caption = 'RHourly Weather Forecast';

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            AutoIncrement = true;
            DataClassification = CustomerContent;
        }
        field(2; "Location Code"; Code[20])
        {
            Caption = 'Location Code';
            DataClassification = CustomerContent;
        }
        field(3; "Forecast Date Time"; DateTime)
        {
            Caption = 'Forecast Date Time';
            DataClassification = CustomerContent;
        }
        field(4; "Temperature"; Decimal)
        {
            Caption = 'Temperature (°C)';
            DecimalPlaces = 1 : 2;
            DataClassification = CustomerContent;
        }
        field(5; "Relative Humidity"; Decimal)
        {
            Caption = 'Relative Humidity (%)';
            DecimalPlaces = 0 : 2;
            DataClassification = CustomerContent;
        }
        field(6; "Precipitation Probability"; Decimal)
        {
            Caption = 'Precipitation Probability (%)';
            DecimalPlaces = 0 : 2;
            DataClassification = CustomerContent;
        }
        field(7; "Wind Speed"; Decimal)
        {
            Caption = 'Wind Speed (km/h)';
            DecimalPlaces = 1 : 2;
            DataClassification = CustomerContent;
        }
        field(8; "Imported At"; DateTime)
        {
            Caption = 'Imported At';
            Editable = false;
            DataClassification = CustomerContent;
        }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
        key(Key2; "Location Code", "Forecast Date Time") { }
    }
}