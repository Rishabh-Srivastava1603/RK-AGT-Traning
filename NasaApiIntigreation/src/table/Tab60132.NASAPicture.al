table 60132 "NASA Picture"
{
    Caption = 'NASA Picture';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "APOD Date"; Date)
        {
            Caption = 'Date';
            DataClassification = CustomerContent;
        }
        field(2; Title; Text[250])
        {
            Caption = 'Title';
            DataClassification = CustomerContent;
        }
        field(3; Explanation; Blob)
        {
            Caption = 'Explanation';
            DataClassification = CustomerContent;
        }
        field(4; "Media Type"; Enum "NASA Media Type")
        {
            Caption = 'Media Type';
            DataClassification = CustomerContent;
        }
        field(5; URL; Text[2048])
        {
            Caption = 'Media URL';
            DataClassification = CustomerContent;
        }
        field(6; "HD URL"; Text[2048])
        {
            Caption = 'High-Definition URL';
            DataClassification = CustomerContent;
        }
        field(7; Copyright; Text[250])
        {
            Caption = 'Copyright';
            DataClassification = CustomerContent;
        }
        field(8; "Service Version"; Text[20])
        {
            Caption = 'Service Version';
            DataClassification = CustomerContent;
        }
        field(9; "Thumbnail URL"; Text[2048])
        {
            Caption = 'Thumbnail URL';
            DataClassification = CustomerContent;
        }
        field(10; Picture; Media)
        {
            Caption = 'Picture';
            DataClassification = CustomerContent;
        }
        field(11; "Picture Set"; MediaSet)
        {
            Caption = 'Picture Set';
            DataClassification = CustomerContent;
        }
    }

    keys
    {
        key(PK; "APOD Date")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
        fieldgroup(Brick; "APOD Date", Title, "Media Type", "Picture Set")
        {
        }
    }
}
