codeunit 60131 "NASA APOD Management"
{
    var
        ApiKeyStorageKeyTok: Label 'NASA_APOD_API_KEY', Locked = true;

    procedure GetAPOD(SelectedDate: Date)
    var
        APISetup: Record "NASA API Setup";
        NASAPicture: Record "NASA Picture";
        ApiResponse: HttpResponseMessage;
        ApiClient: HttpClient;
        ImageDownloadManagement: Codeunit "NASA Image Download Management";
        ApiJson: JsonObject;
        ArticleTitleJson: JsonObject;
        ApiToken: JsonToken;
        ArticleJson: JsonObject;
        ArticleContentJson: JsonObject;
        SearchItemJson: JsonObject;
        SearchResults: JsonArray;
        SearchToken: JsonToken;
        ArticleToken: JsonToken;
        ExplanationOutStream: OutStream;
        ApiResponseText: Text;
        ApiKey: Text;
        ApiUrl: Text;
        DateText: Text;
        SearchUrl: Text;
        ArticleUrl: Text;
        MediaTypeText: Text;
        MediaUrl: Text;
        ArticleTitle: Text;
        RenderedContent: Text;
        ExplanationText: Text;
        ExpectedArticleTitle: Text;
        ArchiveImageUrl: Text;
        ExplanationStartPosition: Integer;
        ExplanationEndPosition: Integer;
        MonthName: Text;
        DayText: Text;
        IsNewRecord: Boolean;
        IsAPODPlaceholder: Boolean;
        ArchiveRecordFound: Boolean;
    begin
        if SelectedDate = 0D then
            Error('Select a date before requesting an APOD.');

        if SelectedDate > Today() then
            Error('You cannot select a future date.');

        if not APISetup.Get() then
            Error('NASA API Setup has not been initialized.');
        if not APISetup.Enabled then
            Error('Enable the NASA API integration in NASA API Setup before requesting an APOD.');

        if not IsolatedStorage.Get(ApiKeyStorageKeyTok, DataScope::Company, ApiKey) or (ApiKey = '') then
            Error('Enter a NASA API key in NASA API Setup before requesting an APOD.');
        //
        DateText := Format(SelectedDate, 0, '<Year4>-<Month,2>-<Day,2>');
        ApiUrl := APISetup."Base URL" + '?date=' + DateText + '&thumbs=true&api_key=' + ApiKey;

        if not ApiClient.Get(ApiUrl, ApiResponse) then
            Error('Could not connect to the NASA APOD service.');
        if not ApiResponse.IsSuccessStatusCode() then
            Error('NASA APOD request failed with HTTP status %1.', ApiResponse.HttpStatusCode());

        ApiResponse.Content().ReadAs(ApiResponseText);
        if not ApiJson.ReadFrom(ApiResponseText) then
            Error('NASA returned an invalid APOD response.');

        if not ApiJson.Get('date', ApiToken) then
            Error('The NASA APOD response does not contain a date.');
        if not ApiJson.Get('title', ApiToken) then
            Error('The NASA APOD response does not contain a title.');
        if not ApiJson.Get('explanation', ApiToken) then
            Error('The NASA APOD response does not contain an explanation.');
        if not ApiJson.Get('media_type', ApiToken) then
            Error('The NASA APOD response does not contain a media type.');
        MediaTypeText := LowerCase(ApiToken.AsValue().AsText());
        IsAPODPlaceholder :=
            (LowerCase(GetJsonText(ApiJson, 'title')) = 'nasa science') or
            (StrPos(LowerCase(GetJsonText(ApiJson, 'url')), 'nasa-logo') > 0);

        IsNewRecord := not NASAPicture.Get(SelectedDate);
        if IsNewRecord then begin
            NASAPicture.Init();
            NASAPicture."APOD Date" := SelectedDate;
        end;
        // json parse
        NASAPicture.Title := CopyStr(GetJsonText(ApiJson, 'title'), 1, MaxStrLen(NASAPicture.Title));
        NASAPicture.Copyright := CopyStr(GetJsonText(ApiJson, 'copyright'), 1, MaxStrLen(NASAPicture.Copyright));
        NASAPicture.URL := CopyStr(GetJsonText(ApiJson, 'url'), 1, MaxStrLen(NASAPicture.URL));
        NASAPicture."HD URL" := CopyStr(GetJsonText(ApiJson, 'hdurl'), 1, MaxStrLen(NASAPicture."HD URL"));
        NASAPicture."Thumbnail URL" := CopyStr(GetJsonText(ApiJson, 'thumbnail_url'), 1, MaxStrLen(NASAPicture."Thumbnail URL"));
        NASAPicture."Service Version" := CopyStr(GetJsonText(ApiJson, 'service_version'), 1, MaxStrLen(NASAPicture."Service Version"));

        case MediaTypeText of
            'image':
                NASAPicture."Media Type" := NASAPicture."Media Type"::Image;
            'video':
                NASAPicture."Media Type" := NASAPicture."Media Type"::Video;
            else
                NASAPicture."Media Type" := NASAPicture."Media Type"::Other;
        end;

        NASAPicture.Explanation.CreateOutStream(ExplanationOutStream, TextEncoding::UTF8);
        ExplanationOutStream.WriteText(GetJsonText(ApiJson, 'explanation'));

        if IsAPODPlaceholder then begin
            MonthName := GetEnglishMonthName(Date2DMY(SelectedDate, 2));
            DayText := Format(Date2DMY(SelectedDate, 1), 0, '<Integer>');
            ExpectedArticleTitle := 'APOD: ' + Format(SelectedDate, 0, '<Year4>') + ' ' + MonthName + ' ' + DayText;
            SearchUrl := 'https://science.nasa.gov/wp-json/wp/v2/search?search=' +
                'APOD-' + Format(SelectedDate, 0, '<Year4>') + '-' + MonthName + '-' + DayText + '&per_page=10';

            if not ApiClient.Get(SearchUrl, ApiResponse) then
                Error('Could not connect to the NASA APOD archive.');
            if not ApiResponse.IsSuccessStatusCode() then
                Error('The NASA APOD archive search failed with HTTP status %1.', ApiResponse.HttpStatusCode());

            ApiResponse.Content().ReadAs(ApiResponseText);
            if not SearchResults.ReadFrom(ApiResponseText) then
                Error('NASA returned an invalid APOD archive search response.');

            foreach SearchToken in SearchResults do begin
                SearchItemJson := SearchToken.AsObject();
                if (GetJsonText(SearchItemJson, 'subtype') = 'image-article') and
                   (StrPos(GetJsonText(SearchItemJson, 'title'), ExpectedArticleTitle) = 1)
                then begin
                    if not SearchItemJson.Get('id', ApiToken) then
                        Error('The NASA APOD archive result does not contain an article ID.');

                    ArticleUrl := 'https://science.nasa.gov/wp-json/wp/v2/image-article/' +
                        Format(ApiToken.AsValue().AsInteger(), 0, '<Integer>');
                    if not ApiClient.Get(ArticleUrl, ApiResponse) then
                        Error('Could not download the APOD entry from the NASA archive.');
                    if not ApiResponse.IsSuccessStatusCode() then
                        Error('The NASA APOD archive entry request failed with HTTP status %1.', ApiResponse.HttpStatusCode());

                    ApiResponse.Content().ReadAs(ApiResponseText);
                    if not ArticleJson.ReadFrom(ApiResponseText) then
                        Error('NASA returned an invalid APOD archive entry.');

                    ArticleJson.Get('title', ArticleToken);
                    ArticleTitleJson := ArticleToken.AsObject();
                    ArticleTitleJson.Get('rendered', ArticleToken);
                    ArticleTitle := ArticleToken.AsValue().AsText();
                    if StrPos(ArticleTitle, ExpectedArticleTitle) = 1 then
                        ArticleTitle := CopyStr(ArticleTitle, StrLen(ExpectedArticleTitle) + 1);

                    if StrPos(ArticleTitle, ' &#8211; ') = 1 then
                        ArticleTitle := CopyStr(ArticleTitle, StrLen(' &#8211; ') + 1)
                    else
                        if StrPos(ArticleTitle, ' – ') = 1 then
                            ArticleTitle := CopyStr(ArticleTitle, StrLen(' – ') + 1)
                        else
                            if StrPos(ArticleTitle, ' &#8212; ') = 1 then
                                ArticleTitle := CopyStr(ArticleTitle, StrLen(' &#8212; ') + 1)
                            else
                                if StrPos(ArticleTitle, ' — ') = 1 then
                                    ArticleTitle := CopyStr(ArticleTitle, StrLen(' — ') + 1)
                                else
                                    if StrPos(ArticleTitle, ' - ') = 1 then
                                        ArticleTitle := CopyStr(ArticleTitle, StrLen(' - ') + 1)
                                    else
                                        if StrPos(ArticleTitle, ': ') = 1 then
                                            ArticleTitle := CopyStr(ArticleTitle, StrLen(': ') + 1);

                    ArticleTitle := DelChr(ArticleTitle, '<', ' ');

                    ArchiveImageUrl := GetJsonText(ArticleJson, 'featured_image_url');
                    if ArchiveImageUrl = '' then
                        Error('The NASA APOD archive entry does not contain an image URL.');

                    NASAPicture.Title := CopyStr(ArticleTitle, 1, MaxStrLen(NASAPicture.Title));
                    NASAPicture.URL := CopyStr(ArchiveImageUrl, 1, MaxStrLen(NASAPicture.URL));
                    NASAPicture."HD URL" := CopyStr(ArchiveImageUrl, 1, MaxStrLen(NASAPicture."HD URL"));
                    NASAPicture."Media Type" := NASAPicture."Media Type"::Image;

                    ArticleJson.Get('content', ArticleToken);
                    ArticleContentJson := ArticleToken.AsObject();
                    ArticleContentJson.Get('rendered', ArticleToken);
                    RenderedContent := ArticleToken.AsValue().AsText();
                    ExplanationStartPosition := StrPos(RenderedContent, '<strong>Explanation:</strong>');
                    if ExplanationStartPosition > 0 then begin
                        ExplanationText := CopyStr(RenderedContent, ExplanationStartPosition + StrLen('<strong>Explanation:</strong>'));
                        ExplanationEndPosition := StrPos(ExplanationText, '</p>');
                        if ExplanationEndPosition > 0 then
                            ExplanationText := CopyStr(ExplanationText, 1, ExplanationEndPosition - 1);
                        ExplanationText := StripHtmlTags(ExplanationText);
                        ExplanationText := ExplanationText.Replace('&nbsp;', ' ');
                        ExplanationText := ExplanationText.Replace('&#8217;', '''');
                        ExplanationText := ExplanationText.Replace('&#8211;', '-');
                        ExplanationText := ExplanationText.Replace('&amp;', '&');
                        NASAPicture.Explanation.CreateOutStream(ExplanationOutStream, TextEncoding::UTF8);
                        ExplanationOutStream.WriteText(ExplanationText);
                    end;

                    ImageDownloadManagement.DownloadImage(ArchiveImageUrl, NASAPicture);
                    ArchiveRecordFound := true;
                    break;
                end;
            end;

            if not ArchiveRecordFound then
                Error('NASA APOD returned placeholder metadata, and no matching picture was found in the NASA archive for %1.', SelectedDate);
        end else begin
            case MediaTypeText of
                'image':
                    begin
                        MediaUrl := GetJsonText(ApiJson, 'hdurl');
                        if MediaUrl = '' then
                            MediaUrl := GetJsonText(ApiJson, 'url');
                    end;
                'video':
                    MediaUrl := GetJsonText(ApiJson, 'thumbnail_url');
            end;

            if ((MediaTypeText = 'image') or (MediaTypeText = 'video')) and (MediaUrl <> '') then
                ImageDownloadManagement.DownloadImage(MediaUrl, NASAPicture)
            else
                Clear(NASAPicture."Picture Set");
        end;

        if IsNewRecord then
            NASAPicture.Insert(true)
        else
            NASAPicture.Modify(true);

        Commit();
        Page.RunModal(Page::"NASA Picture Card", NASAPicture);
        Page.RunModal(Page::"NASA APOD Image Viewer", NASAPicture);
    end;

    local procedure GetJsonText(ApiJson: JsonObject; PropertyName: Text): Text
    var
        JsonToken: JsonToken;
    begin
        if not ApiJson.Get(PropertyName, JsonToken) then
            exit('');
        if JsonToken.AsValue().IsNull() then
            exit('');

        exit(JsonToken.AsValue().AsText());
    end;

    local procedure GetEnglishMonthName(MonthNumber: Integer): Text
    begin
        case MonthNumber of
            1:
                exit('January');
            2:
                exit('February');
            3:
                exit('March');
            4:
                exit('April');
            5:
                exit('May');
            6:
                exit('June');
            7:
                exit('July');
            8:
                exit('August');
            9:
                exit('September');
            10:
                exit('October');
            11:
                exit('November');
            12:
                exit('December');
        end;
    end;

    local procedure StripHtmlTags(HtmlText: Text): Text
    var
        CharacterIndex: Integer;
        CurrentCharacter: Text[1];
        IsInsideTag: Boolean;
        PlainText: Text;
    begin
        for CharacterIndex := 1 to StrLen(HtmlText) do begin
            CurrentCharacter := CopyStr(HtmlText, CharacterIndex, 1);
            if CurrentCharacter = '<' then
                IsInsideTag := true
            else
                if CurrentCharacter = '>' then
                    IsInsideTag := false
                else
                    if not IsInsideTag then
                        PlainText += CurrentCharacter;
        end;

        exit(PlainText);
    end;

}
