page 60144 "NASA APOD Image Viewer"
{
    PageType = Card;
    SourceTable = "NASA Picture";
    Caption = 'NASA APOD Image';
    ApplicationArea = All;
    Editable = false;

    layout
    {
        area(Content)
        {
            part(APODImage; "NASA APOD Image Part")
            {
                ApplicationArea = All;
                SubPageLink = "APOD Date" = field("APOD Date");
                UpdatePropagation = Both;
            }
        }
    }

    trigger OnOpenPage()
    begin
        if Rec."Picture Set".Count() = 0 then
            Error('No image is stored for this APOD.');
    end;
}
