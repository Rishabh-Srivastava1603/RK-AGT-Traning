page 60145 "NASA APOD Image Part"
{
    PageType = CardPart;
    SourceTable = "NASA Picture";
    Caption = 'NASA APOD Image';
    ApplicationArea = All;
    Editable = false;

    layout
    {
        area(Content)
        {
            field(Picture; Rec."Picture Set")
            {
                ApplicationArea = All;
                ShowCaption = false;
                ToolTip = 'Displays the NASA Astronomy Picture of the Day.';
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        if Rec."Picture Set".Count() = 0 then
            Error('No image is stored for this APOD.');
    end;
}
