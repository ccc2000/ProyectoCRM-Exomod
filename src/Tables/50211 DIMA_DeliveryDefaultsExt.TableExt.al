tableextension 50209 "DIMA Opp Delivery Ext" extends "DIMA Opportunity Delivery"
{
    fields
    {
        // Datos opcionales que se copian a la linea del pedido al ganar.
        field(50201; "DIMA Location Code"; Code[10])
        {
            Caption = 'Almacen';
            DataClassification = CustomerContent;
            TableRelation = Location.Code;
        }
        field(50202; "DIMA Sucursal"; Code[20])
        {
            Caption = 'Sucursal';
            DataClassification = CustomerContent;
            TableRelation = "Dimension Value".Code where("Dimension Code" = filter('SUCURSAL'));
        }
        field(50203; "DIMA Area Negocio"; Code[20])
        {
            Caption = 'Area de negocio';
            DataClassification = CustomerContent;
            TableRelation = "Dimension Value".Code where("Dimension Code" = filter('AREA-NEG'));
        }
        field(50204; "DIMA Partida Presupuesto"; Code[20])
        {
            Caption = 'Partida presupuesto';
            DataClassification = CustomerContent;
            TableRelation = "Dimension Value".Code where("Dimension Code" = filter('PARTIDA-PRESUPUESTO'));
        }
    }
}
