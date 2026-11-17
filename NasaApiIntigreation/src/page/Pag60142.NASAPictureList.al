page 60142 "NASA Picture List"
{
    PageType = List;
    SourceTable = "NASA Picture";
    Caption = 'NASA Pictures';
    ApplicationArea = All;
    UsageCategory = Lists;
    CardPageId = "NASA Picture Card";

    layout
    {
        area(Content)
        {
            repeater(General)
            {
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
                    ToolTip = 'Specifies whether the APOD is an image, video, or other media.';
                }
                field(Copyright; Rec.Copyright)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the media copyright holder, if provided.';
                }
            }
        }
    }
}
