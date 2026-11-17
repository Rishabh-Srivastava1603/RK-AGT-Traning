page 60140 "NASA API Setup"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = Administration;
    SourceTable = "NASA API Setup";
    Caption = 'RNASA API Setup';
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General Settings';

                field(Enabled; Rec.Enabled)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether the NASA API integration is enabled.';
                }
                field("Base URL"; Rec."Base URL")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the NASA APOD endpoint URL.';
                }
            }

            group(Authentication)
            {
                Caption = 'Authentication';

                field(ApiKeyField; ApiKeyText)
                {
                    ApplicationArea = All;
                    Caption = 'NASA API Key';
                    ToolTip = 'Enter your NASA API key. It is saved securely in Isolated Storage.';
                    ExtendedDatatype = Masked;

                    trigger OnValidate()
                    begin
                        SetApiKey(ApiKeyText);
                        CurrPage.Update(false);
                    end;
                }
                field(ApiKeyConfigured; HasApiKey())
                {
                    ApplicationArea = All;
                    Caption = 'API Key Configured';
                    ToolTip = 'Indicates whether an API key is stored.';
                    Editable = false;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(GetAPOD)
            {
                ApplicationArea = All;
                Caption = 'Get APOD';
                ToolTip = 'Retrieve an astronomy picture from NASA for today or a selected date.';
                Image = Picture;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                PromotedOnly = true;

                trigger OnAction()
                var
                    SelectedDate: Date;
                    DateSelectionPage: Page "NASA APOD Date Selection";
                    APODManagement: Codeunit "NASA APOD Management";
                begin
                    DateSelectionPage.SetSelectedDate(Today());
                    if DateSelectionPage.RunModal() <> Action::OK then
                        exit;

                    SelectedDate := DateSelectionPage.GetSelectedDate();

                    if SelectedDate > Today() then
                        Error('You cannot select a future date.');

                    APODManagement.GetAPOD(SelectedDate);
                end;
            }
        }
    }

    var
        ApiKeyText: Text;
        IsolatedStorageKeyTok: Label 'NASA_APOD_API_KEY', Locked = true;

    trigger OnOpenPage()
    begin
        if not Rec.Get() then begin
            Rec.Init();
            Rec."Primary Key" := '';
            Rec."Base URL" := 'https://api.nasa.gov/planetary/apod';
            Rec.Insert();
        end;

        if HasApiKey() then
            ApiKeyText := '********'
        else
            ApiKeyText := '';
    end;

    local procedure SetApiKey(NewKey: Text)
    begin
        if NewKey = '' then begin
            if IsolatedStorage.Contains(IsolatedStorageKeyTok, DataScope::Company) then
                IsolatedStorage.Delete(IsolatedStorageKeyTok, DataScope::Company);
        end else
            IsolatedStorage.Set(IsolatedStorageKeyTok, NewKey, DataScope::Company);
    end;

    local procedure HasApiKey(): Boolean
    begin
        exit(IsolatedStorage.Contains(IsolatedStorageKeyTok, DataScope::Company));
    end;
}