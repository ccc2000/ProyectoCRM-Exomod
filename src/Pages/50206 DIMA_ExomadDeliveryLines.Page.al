page 50206 "DIMA Exomad Delivery Lines API"
{
    PageType = API;

    APIPublisher = 'dima';
    APIGroup = 'crm';
    APIVersion = 'v1.0';

    EntityName = 'exomadDeliveryLine';
    EntitySetName = 'exomadDeliveryLines';

    SourceTable = "DIMA Opportunity Delivery";
    ODataKeyFields = SystemId;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(id; Rec.SystemId) { Editable = false; }
                field(opportunityNo; Rec."Opportunity No.") { }
                field(lineNumber; Rec."Line No.") { Editable = false; }
                field(itemNo; Rec."Nro. Producto") { }
                field(description; Rec.Descripcion) { Editable = false; }
                field(unitOfMeasure; Rec."Unidad Medida") { Editable = false; }
                field(quantity; Rec.Cantidad) { }
                field(unitPrice; Rec."Precio Unitario") { }
                field(amount; Rec.Importe) { Editable = false; }
                field(deliveryDate; Rec."Fecha Entrega") { }
                // CAMBIO API: datos opcionales que se copian al pedido al ganar.
                field(locationCode; Rec."DIMA Location Code") { }
                field(sucursal; Rec."DIMA Sucursal") { }
                field(areaNegocio; Rec."DIMA Area Negocio") { }
                field(partidaPresupuesto; Rec."DIMA Partida Presupuesto") { }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        TempLine: Record "DIMA Opportunity Delivery" temporary;
        Opportunity: Record Opportunity;
    begin
        TempLine := Rec;

        if not Opportunity.Get(TempLine."Opportunity No.") then
            Error('Opportunity %1 not found.', TempLine."Opportunity No.");

        // Se validan en orden para que el importe se calcule bien.
        Rec.Init();
        Rec."Opportunity No." := TempLine."Opportunity No.";
        Rec.Validate("Nro. Producto", TempLine."Nro. Producto");
        Rec.Validate(Cantidad, TempLine.Cantidad);
        Rec.Validate("Precio Unitario", TempLine."Precio Unitario");
        Rec.Validate("Fecha Entrega", TempLine."Fecha Entrega");

        // CAMBIO API: se conservan los datos opcionales del JSON.
        Rec.Validate("DIMA Location Code", TempLine."DIMA Location Code");
        Rec.Validate("DIMA Sucursal", TempLine."DIMA Sucursal");
        Rec.Validate("DIMA Area Negocio", TempLine."DIMA Area Negocio");
        Rec.Validate("DIMA Partida Presupuesto", TempLine."DIMA Partida Presupuesto");

        exit(true);
    end;
}
