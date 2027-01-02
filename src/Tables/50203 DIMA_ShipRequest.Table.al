table 50203 "DIMA Ship Request"
{
    // Tabla temporal: solo lleva los datos que manda Francesco (pedido, almacen, cantidad).
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; "Order No."; Code[20]) { }
        field(3; "Location Code"; Code[10]) { }
        field(4; Quantity; Decimal) { DecimalPlaces = 0 : 5; }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}
