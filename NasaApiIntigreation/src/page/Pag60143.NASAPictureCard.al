page 60143 "NASA Picture Card"
{
    PageType = Card;
    SourceTable = "NASA Picture";
    Caption = 'NASA Picture';
    ApplicationArea = All;
    Editable = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Picture; Rec."Picture Set")
                {
                    ApplicationArea = All;
                    ShowCaption = false;
                    ToolTip = 'Displays the stored astronomy picture.';
                }
                field("APOD Date"; Rec."APOD Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the date of the astronomy picture.';
                }
                field(Title; Rec.Title)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the title of the astronomy picture.';
                }
                field("Media Type"; Rec."Media Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the type of media returned by NASA.';
                }
                field(Copyright; Rec.Copyright)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the media copyright holder, if provided.';
                }
                field(Explanation; ExplanationText)
                {
                    ApplicationArea = All;
                    MultiLine = true;
                    ToolTip = 'Displays NASA''s explanation of the astronomy picture.';
                }
                field(URL; Rec.URL)
                {
                    ApplicationArea = All;
                    ExtendedDatatype = URL;
                    ToolTip = 'Specifies the media URL.';
                }
                field("HD URL"; Rec."HD URL")
                {
                    ApplicationArea = All;
                    ExtendedDatatype = URL;
                    ToolTip = 'Specifies the high-definition media URL, if available.';
                }
                field("Thumbnail URL"; Rec."Thumbnail URL")
                {
                    ApplicationArea = All;
                    ExtendedDatatype = URL;
                    ToolTip = 'Specifies the thumbnail URL for video media, if available.';
                }
                field("Service Version"; Rec."Service Version")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the NASA APOD service version.';
                }
            }
        }
    }

    var
        ExplanationText: Text;

    trigger OnAfterGetRecord()
    var
        ExplanationInStream: InStream;
    begin
        Clear(ExplanationText);
        if Rec.Explanation.HasValue() then begin
            Rec.Explanation.CreateInStream(ExplanationInStream, TextEncoding::UTF8);
            ExplanationInStream.ReadText(ExplanationText);
        end;
    end;
}
