permissionset 60100 "Practice COGS Report"
{
    Assignable = true;
    Caption = 'Practice COGS Report';

    Permissions =
        tabledata "Practice COGS Report Buffer" = RIMD,
        table "Practice COGS Report Buffer" = X,
        codeunit "Practice COGS Management" = X,
        page "Practice COGS Report Buffer" = X,
        page "Practice COGS Run Params" = X,
        tabledata "Sales Invoice Line" = R,
        tabledata "Sales Invoice Header" = R,
        tabledata Item = R,
        tabledata "Item Unit of Measure" = R,
        tabledata Customer = R,
        tabledata "Salesperson/Purchaser" = R;
}
