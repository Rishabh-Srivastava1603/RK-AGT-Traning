table 60140 "Weather Location"
{
    DataClassification = ToBeClassified;
    Caption = 'RWeather Location';
    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';

            DataClassification = CustomerContent;
        }
        field(2; "Location Code"; Code[20])
        {
            Caption = 'Location Code';
            NotBlank = true;
            DataClassification = CustomerContent;
        }
        field(3; "Location Name"; Text[100])
        {
            Caption = 'Location Name';
            DataClassification = CustomerContent;
        }
        field(4; "Latitude"; Decimal)
        {
            Caption = 'Latitude';
            DecimalPlaces = 2 : 6;
            DataClassification = CustomerContent;
            trigger OnValidate()
            begin
                if ("Latitude" < -90) or ("Latitude" > 90) then
                    Error('Invalid Latitude %1. Latitude must be between -90 and 90 degrees.', "Latitude");
            end;
        }
        field(5; "Longitude"; Decimal)
        {
            Caption = 'Longitude';
            DecimalPlaces = 2 : 6;
            DataClassification = CustomerContent;
            trigger OnValidate()
            begin
                if ("Longitude" < -180) or ("Longitude" > 180) then
                    Error('Invalid Longitude %1. Longitude must be between -180 and 180 degrees.', "Longitude");
            end;
        }
        field(6; "Time Zone"; Text[50])
        {
            Caption = 'Time Zone';
            DataClassification = CustomerContent;
        }
        field(7; "Last Updated At"; DateTime)
        {
            Caption = 'Last Updated At';
            Editable = false;
            DataClassification = CustomerContent;
        }
    }
    keys
    {
        key(PK; "Location Code")
        {
            Clustered = true;
        }
        key(EntryNo; "Entry No.")
        {
        }
    }

    trigger OnModify()
    begin
        "Last Updated At" := CurrentDateTime();
    end;
}