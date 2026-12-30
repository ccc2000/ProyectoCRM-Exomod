page 50208 "DIMA Exomad Shipment API"
{
    PageType = API;

    APIPublisher = 'dima';
    APIGroup = 'crm';
    APIVersion = 'v1.0';

    EntityName = 'exomadShipment';
    EntitySetName = 'exomadShipments';

    SourceTable = "Sales Header";
    SourceTableView = where("Document Type" = const(Order));
    ODataKeyFields = SystemId;

    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(id; Rec.SystemId) { Editable = false; }
                field(number; Rec."No.") { Editable = false; }
                field(status; Rec.Status) { Editable = false; }
            }
        }
    }

    [ServiceEnabled]
    procedure shipOnly(var ActionContext: WebServiceActionContext)
    var
        SalesLine: Record "Sales Line";
        SalesPost: Codeunit "Sales-Post";
    begin
        // Solo envia lo que tenga Cantidad a enviar mayor que cero.
        SalesLine.SetRange("Document Type", Rec."Document Type");
        SalesLine.SetRange("Document No.", Rec."No.");
        SalesLine.SetFilter("Qty. to Ship", '>0');
        if SalesLine.IsEmpty() then
            Error('Order %1 has no lines with Qty. to Ship greater than zero.', Rec."No.");

        // Registra el envio sin facturar.
        Rec.Ship := true;
        Rec.Invoice := false;
        SalesPost.Run(Rec);

        Rec.Get(Rec."Document Type", Rec."No.");

        ActionContext.SetObjectType(ObjectType::Page);
        ActionContext.SetObjectId(Page::"DIMA Exomad Shipment API");
        ActionContext.AddEntityKey(Rec.FieldNo(SystemId), Rec.SystemId);
        ActionContext.SetResultCode(WebServiceActionResultCode::Updated);
    end;
}
