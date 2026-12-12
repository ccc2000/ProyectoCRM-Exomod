tableextension 50210 "DIMA Item Journal Line Ext" extends "Item Journal Line"
{
    fields
    {
        field(50200; "DIMA Created By API"; Boolean)
        {
            Caption = 'Registrado desde API';
            DataClassification = SystemMetadata;
        }
    }
}