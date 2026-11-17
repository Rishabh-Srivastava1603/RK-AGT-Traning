codeunit 60134 "NASA Image Download Management"
{
    procedure DownloadImage(ImageUrl: Text; var NASAPicture: Record "NASA Picture")
    var
        ImageClient: HttpClient;
        ImageResponse: HttpResponseMessage;
        ImageInStream: InStream;
        ImageHeaders: HttpHeaders;
        ContentTypeValues: List of [Text];
        ContentType: Text;
    begin
        if ImageUrl = '' then
            Error('The NASA response does not contain an image URL.');

        if not ImageClient.Get(ImageUrl, ImageResponse) then
            Error('Could not connect to download the NASA image.');

        if not ImageResponse.IsSuccessStatusCode() then
            Error('Downloading the NASA image failed with HTTP status %1.', ImageResponse.HttpStatusCode());

        ImageResponse.Content().GetHeaders(ImageHeaders);
        if ImageHeaders.GetValues('Content-Type', ContentTypeValues) then begin
            if ContentTypeValues.Count() = 0 then
                Error('NASA did not return a content type for the image.');

            ContentType := LowerCase(ContentTypeValues.Get(1));
            if StrPos(ContentType, 'image/') <> 1 then
                Error('NASA returned %1 instead of an image. Verify the APOD image URL.', ContentType);
        end;

        ImageResponse.Content().ReadAs(ImageInStream);
        Clear(NASAPicture."Picture Set");
        NASAPicture."Picture Set".ImportStream(ImageInStream, NASAPicture.Title);
    end;
}
