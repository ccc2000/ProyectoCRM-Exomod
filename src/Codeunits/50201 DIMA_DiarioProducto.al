
codeunit 50201 "DIMA API Item Journal Mgt."
{
    [EventSubscriber(
        ObjectType::Table,
        Database::"Item Journal Line",
        'OnAfterInsertEvent',
        '',
        false,
        false)]
    local procedure ItemJournalLineOnAfterInsert(
        var Rec: Record "Item Journal Line";
        RunTrigger: Boolean)
    var
        ItemJournalBatch: Record "Item Journal Batch";
        ItemJournalLine: Record "Item Journal Line";
        NoSeries: Codeunit "No. Series";
        NextDocumentNo: Code[20];
    begin
        if not Rec."DIMA Created By API" then
            exit;

        if not ItemJournalBatch.Get(
            Rec."Journal Template Name",
            Rec."Journal Batch Name")
        then
            Error('No se encontró la sección del diario.');

        if ItemJournalBatch."No. Series" = '' then
            Error(
                'La sección %1 no tiene configurada una serie numérica.',
                Rec."Journal Batch Name");

        ItemJournalLine.SetRange(
            "Journal Template Name",
            Rec."Journal Template Name");

        ItemJournalLine.SetRange(
            "Journal Batch Name",
            Rec."Journal Batch Name");

        ItemJournalLine.SetFilter(
            "Line No.",
            '<>%1',
            Rec."Line No.");

        if ItemJournalLine.FindLast() then begin
            // Segunda línea en adelante.
            NextDocumentNo := IncStr(
                ItemJournalLine."Document No.");
        end else begin
            // Primera línea: consultar sin consumir.
            NextDocumentNo := NoSeries.PeekNextNo(
                ItemJournalBatch."No. Series",
                Rec."Posting Date");
        end;

        Rec."Document No." := NextDocumentNo;
        Rec.Modify(true);
    end;
}
