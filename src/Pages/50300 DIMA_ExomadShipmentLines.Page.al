page 50300 "DIMA Exomad Shipment Lines API"
{
    PageType = API;

    APIPublisher = 'dima';
    APIGroup = 'crm';
    APIVersion = 'v1.0';

    EntityName = 'exomadShipmentLine';
    EntitySetName = 'exomadShipmentLines';

    SourceTable = "DIMA Ship Request";
    SourceTableTemporary = true;
    ODataKeyFields = SystemId;
    DelayedInsert = true;

    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(id; Rec.SystemId) { Editable = false; }
                field(orderNo; Rec."Order No.") { }
                field(locationCode; Rec."Location Code") { }
                field(quantity; Rec.Quantity) { }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        ShipSplitMgt: Codeunit "DIMA Ship Split Mgt";
    begin
        // Prepara las lineas del pedido (no registra la remision).
        ShipSplitMgt.PrepareShipment(Rec."Order No.", Rec."Location Code", Rec.Quantity);

        Rec."Entry No." := 1;
        exit(true);
    end;
}
