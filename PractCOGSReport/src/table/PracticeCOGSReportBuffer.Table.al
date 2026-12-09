table 60100 "Practice COGS Report Buffer"
{
    Caption = 'Practice COGS Report Buffer';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            AutoIncrement = true;
        }
        field(2; Category; Text[100])
        {
            Caption = 'Category';
        }
        field(3; "Item No."; Code[20])
        {
            Caption = 'Item No.';
            TableRelation = Item."No.";
        }
        field(4; Description; Text[100])
        {
            Caption = 'Description';
        }
        field(5; "Each Cost"; Decimal)
        {
            Caption = 'Each Cost';
            DecimalPlaces = 0 : 4;
        }
        field(6; "Eaches Count"; Decimal)
        {
            Caption = 'Eaches Count';
            DecimalPlaces = 0 : 5;
        }
        field(7; "Eaches Cost"; Decimal)
        {
            Caption = 'Eaches Cost';
            DecimalPlaces = 0 : 4;
        }
        field(8; "Total Sales"; Decimal)
        {
            Caption = 'Total Sales';
            DecimalPlaces = 0 : 4;
        }
        field(9; "Gross Profit"; Decimal)
        {
            Caption = 'Gross Profit';
            DecimalPlaces = 0 : 4;
        }
        field(10; "Gross Margin"; Decimal)
        {
            Caption = 'Gross Margin';
            DecimalPlaces = 0 : 4;
        }
        field(11; "Report Start Date"; Date)
        {
            Caption = 'Report Start Date';
        }
        field(12; "Report End Date"; Date)
        {
            Caption = 'Report End Date';
        }
        field(13; "Last Calculated At"; DateTime)
        {
            Caption = 'Last Calculated At';
        }
        field(14; "Report Run ID"; Guid)
        {
            Caption = 'Report Run ID';
        }
        field(15; "Expected Record Count"; Integer)
        {
            Caption = 'Expected Record Count';
        }
        field(16; "Cost Available"; Boolean)
        {
            Caption = 'Cost Available';
        }
    }

    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
        key(ItemLookup; "Item No.")
        {
        }
        key(RunCategoryItem; "Report Run ID", Category, "Item No.")
        {
        }
    }
}
