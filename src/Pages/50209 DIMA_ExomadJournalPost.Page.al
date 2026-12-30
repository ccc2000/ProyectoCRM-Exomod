page 50209 "DIMA Exomad Journal Post API"
{
    PageType = API;

    APIPublisher = 'dima';
    APIGroup = 'crm';
    APIVersion = 'v1.0';

    EntityName = 'exomadJournalPost';
    EntitySetName = 'exomadJournalPosts';

    SourceTable = "Item Journal Batch";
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
                field(name; Rec.Name) { Editable = false; }
                field(journalTemplateName; Rec."Journal Template Name") { Editable = false; }
            }
        }
    }

    [ServiceEnabled]
    procedure postJournal(var ActionContext: WebServiceActionContext)
    var
        ItemJournalLine: Record "Item Journal Line";
        ItemJnlPostBatch: Codeunit "Item Jnl.-Post Batch";
    begin
        // Solo las lineas creadas por la API.
        ItemJournalLine.SetRange("Journal Template Name", Rec."Journal Template Name");
        ItemJournalLine.SetRange("Journal Batch Name", Rec.Name);
        ItemJournalLine.SetRange("DIMA Created By API", true);
        if ItemJournalLine.IsEmpty() then
            Error('Journal %1 has no lines created by the API.', Rec.Name);

        // Carga una linea para que el registro conozca el diario.
        ItemJournalLine.FindFirst();

        // Registra el diario sin abrir ventanas de confirmacion.
        ItemJnlPostBatch.Run(ItemJournalLine);

        ActionContext.SetObjectType(ObjectType::Page);
        ActionContext.SetObjectId(Page::"DIMA Exomad Journal Post API");
        ActionContext.AddEntityKey(Rec.FieldNo(SystemId), Rec.SystemId);
        ActionContext.SetResultCode(WebServiceActionResultCode::Updated);
    end;
}
