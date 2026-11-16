codeunit 60148 "Weather Management"
{
    procedure FetchWeatherForLocation(WeatherLocation: Record "Weather Location")
    var
        Client: HttpClient;
        Response: HttpResponseMessage;
        ResponseContent: HttpContent;
        ResponseText: Text;
        RequestUrl: Text;
        WeatherData: JsonObject;
        CurrentData: JsonObject;
        HourlyData: JsonObject;
        CurrentToken: JsonToken;
        HourlyToken: JsonToken;
        TemperatureArray: JsonArray;
        HumidityArray: JsonArray;
        PrecipitationArray: JsonArray;
        WindSpeedArray: JsonArray;
        TimeArray: JsonArray;
        CurrentWeather: Record "Current Weather";
        CurrentTime: DateTime;
        CurrentTemperature: Decimal;
        CurrentHumidity: Decimal;
        CurrentWindSpeed: Decimal;
        HourlyCount: Integer;
        Index: Integer;
    begin
        if WeatherLocation."Location Code" = '' then
            Error('A location code is required to fetch weather.');
        if (WeatherLocation.Latitude < -90) or (WeatherLocation.Latitude > 90) then
            Error('Latitude must be between -90 and 90 degrees.');
        if (WeatherLocation.Longitude < -180) or (WeatherLocation.Longitude > 180) then
            Error('Longitude must be between -180 and 180 degrees.');

        RequestUrl := StrSubstNo(
            'https://api.open-meteo.com/v1/forecast?latitude=%1&longitude=%2&current=temperature_2m,relative_humidity_2m,wind_speed_10m&hourly=temperature_2m,relative_humidity_2m,precipitation_probability,wind_speed_10m&forecast_hours=24&timezone=UTC',
            Format(WeatherLocation.Latitude, 0, 9),
            Format(WeatherLocation.Longitude, 0, 9));

        if not Client.Get(RequestUrl, Response) then
            Error('The request to Open-Meteo failed. Check the internet connection and try again.');
        if not Response.IsSuccessStatusCode() then
            Error('Open-Meteo returned HTTP status %1 (%2).', Response.HttpStatusCode(), Response.ReasonPhrase());

        ResponseContent := Response.Content();
        ResponseContent.ReadAs(ResponseText);
        if not WeatherData.ReadFrom(ResponseText) then
            Error('Open-Meteo returned an invalid JSON response.');
        if not WeatherData.Get('current', CurrentToken) then
            Error('The Open-Meteo response does not contain current weather data.');
        if not WeatherData.Get('hourly', HourlyToken) then
            Error('The Open-Meteo response does not contain hourly forecast data.');

        CurrentData := CurrentToken.AsObject();
        HourlyData := HourlyToken.AsObject();

        CurrentTime := ParseUtcDateTime(GetRequiredText(CurrentData, 'time'));
        CurrentTemperature := GetRequiredDecimal(CurrentData, 'temperature_2m');
        CurrentHumidity := GetRequiredDecimal(CurrentData, 'relative_humidity_2m');
        CurrentWindSpeed := GetRequiredDecimal(CurrentData, 'wind_speed_10m');

        CurrentWeather.Init();
        CurrentWeather."Location Code" := WeatherLocation."Location Code";
        CurrentWeather."Weather Date Time" := CurrentTime;
        CurrentWeather.Temperature := CurrentTemperature;
        CurrentWeather."Relative Humidity" := CurrentHumidity;
        CurrentWeather."Wind Speed" := CurrentWindSpeed;
        CurrentWeather."Imported At" := CurrentDateTime();
        CurrentWeather.Insert(true);

        if not HourlyData.Get('time', CurrentToken) then
            Error('The Open-Meteo response does not contain hourly forecast times.');
        TimeArray := CurrentToken.AsArray();
        if not HourlyData.Get('temperature_2m', CurrentToken) then
            Error('The Open-Meteo response does not contain hourly temperatures.');
        TemperatureArray := CurrentToken.AsArray();
        if not HourlyData.Get('relative_humidity_2m', CurrentToken) then
            Error('The Open-Meteo response does not contain hourly humidity.');
        HumidityArray := CurrentToken.AsArray();
        if not HourlyData.Get('precipitation_probability', CurrentToken) then
            Error('The Open-Meteo response does not contain precipitation probabilities.');
        PrecipitationArray := CurrentToken.AsArray();
        if not HourlyData.Get('wind_speed_10m', CurrentToken) then
            Error('The Open-Meteo response does not contain hourly wind speeds.');
        WindSpeedArray := CurrentToken.AsArray();

        HourlyCount := TimeArray.Count();
        if (TemperatureArray.Count() <> HourlyCount) or
           (HumidityArray.Count() <> HourlyCount) or
           (PrecipitationArray.Count() <> HourlyCount) or
           (WindSpeedArray.Count() <> HourlyCount)
        then
            Error('Open-Meteo returned incomplete hourly forecast data.');

        for Index := 0 to HourlyCount - 1 do
            UpsertHourlyForecast(
                WeatherLocation."Location Code",
                ParseUtcDateTime(GetRequiredTextAt(TimeArray, Index)),
                GetRequiredDecimalAt(TemperatureArray, Index),
                GetRequiredDecimalAt(HumidityArray, Index),
                GetRequiredDecimalAt(PrecipitationArray, Index),
                GetRequiredDecimalAt(WindSpeedArray, Index));

        Message(
            'Weather data fetched:\City - %1\Temperature - %2 °C\Wind speed - %3 km/h\Humidity - %4%%\Time - %5',
            WeatherLocation."Location Name",
            CurrentTemperature,
            CurrentWindSpeed,
            CurrentHumidity,
            Format(CurrentTime, 0, 9));
    end;

    local procedure UpsertHourlyForecast(LocationCode: Code[20]; ForecastDateTime: DateTime; Temperature: Decimal; RelativeHumidity: Decimal; PrecipitationProbability: Decimal; WindSpeed: Decimal)
    var
        HourlyForecast: Record "Hourly Weather Forecast";
    begin
        HourlyForecast.SetRange("Location Code", LocationCode);
        HourlyForecast.SetRange("Forecast Date Time", ForecastDateTime);
        if HourlyForecast.FindFirst() then begin
            HourlyForecast.Temperature := Temperature;
            HourlyForecast."Relative Humidity" := RelativeHumidity;
            HourlyForecast."Precipitation Probability" := PrecipitationProbability;
            HourlyForecast."Wind Speed" := WindSpeed;
            HourlyForecast."Imported At" := CurrentDateTime();
            HourlyForecast.Modify(true);
        end else begin
            HourlyForecast.Init();
            HourlyForecast."Location Code" := LocationCode;
            HourlyForecast."Forecast Date Time" := ForecastDateTime;
            HourlyForecast.Temperature := Temperature;
            HourlyForecast."Relative Humidity" := RelativeHumidity;
            HourlyForecast."Precipitation Probability" := PrecipitationProbability;
            HourlyForecast."Wind Speed" := WindSpeed;
            HourlyForecast."Imported At" := CurrentDateTime();
            HourlyForecast.Insert(true);
        end;
    end;

    local procedure GetRequiredText(JsonObjectValue: JsonObject; PropertyName: Text): Text
    var
        Token: JsonToken;
    begin
        if not JsonObjectValue.Get(PropertyName, Token) then
            Error('The Open-Meteo response is missing the %1 value.', PropertyName);
        if not Token.IsValue() then
            Error('The Open-Meteo response has an invalid %1 value.', PropertyName);

        exit(Token.AsValue().AsText());
    end;

    local procedure GetRequiredDecimal(JsonObjectValue: JsonObject; PropertyName: Text): Decimal
    var
        Token: JsonToken;
    begin
        if not JsonObjectValue.Get(PropertyName, Token) then
            Error('The Open-Meteo response is missing the %1 value.', PropertyName);
        if not Token.IsValue() then
            Error('The Open-Meteo response has an invalid %1 value.', PropertyName);

        exit(Token.AsValue().AsDecimal());
    end;

    local procedure GetRequiredTextAt(JsonArrayValue: JsonArray; Index: Integer): Text
    var
        Token: JsonToken;
    begin
        if not JsonArrayValue.Get(Index, Token) then
            Error('The Open-Meteo response is missing hourly time at index %1.', Index);
        if not Token.IsValue() then
            Error('The Open-Meteo response has an invalid hourly time at index %1.', Index);

        exit(Token.AsValue().AsText());
    end;

    local procedure GetRequiredDecimalAt(JsonArrayValue: JsonArray; Index: Integer): Decimal
    var
        Token: JsonToken;
    begin
        if not JsonArrayValue.Get(Index, Token) then
            Error('The Open-Meteo response is missing hourly data at index %1.', Index);
        if not Token.IsValue() then
            Error('The Open-Meteo response has an invalid hourly value at index %1.', Index);

        exit(Token.AsValue().AsDecimal());
    end;

    local procedure ParseUtcDateTime(DateTimeText: Text): DateTime
    var
        ParsedDateTime: DateTime;
    begin
        if StrLen(DateTimeText) = 16 then
            DateTimeText += ':00';
        if CopyStr(DateTimeText, StrLen(DateTimeText), 1) <> 'Z' then
            DateTimeText += 'Z';
        if not Evaluate(ParsedDateTime, DateTimeText) then
            Error('Open-Meteo returned an invalid date and time: %1.', DateTimeText);

        exit(ParsedDateTime);
    end;
}
