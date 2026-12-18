page 50205 "DIMA Exomad Oportunities API"
{
    PageType = API;

    APIPublisher = 'dima';
    APIGroup = 'crm';
    APIVersion = 'v1.0';

    EntityName = 'exomadOportunity';
    EntitySetName = 'exomadOportunities';

    DelayedInsert = true;

    SourceTable = Opportunity;
    ODataKeyFields = SystemId;

    InsertAllowed = true;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(id; Rec.SystemId) { Editable = false; }
                field(Description; Rec."Description")
                {
                    trigger OnValidate()
                    begin
                        RegisterFieldSet(Rec.FieldNo("Description"));
                    end;
                }
                field(Contact; Rec."Contact No.")
                {
                    trigger OnValidate()
                    begin
                        RegisterFieldSet(Rec.FieldNo("Contact No."));
                    end;
                }
            }
        }
    }

    var
        TempFieldSet: Record Field temporary;

    local procedure RegisterFieldSet(FieldNumber: Integer)
    begin
        if not TempFieldSet.Get(Database::Customer, FieldNumber) then begin
            TempFieldSet.Init();
            TempFieldSet.TableNo := Database::Customer;
            TempFieldSet."No." := FieldNumber;
            TempFieldSet.Insert();
        end;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.SetDefaultSalesCycle();
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Opportunity: Record Opportunity;
    begin
        // Validaciones
        if not TempFieldSet.Get(Database::Customer, Rec.FieldNo(Description)) then
            Error('Description is required.');
        if not TempFieldSet.Get(Database::Customer, Rec.FieldNo("Contact No.")) then
            Error('Contact is required.');
        Opportunity.Init();
        Opportunity.Validate("Description", Rec.Description);
        Opportunity.Validate("Contact No.", Rec."Contact No.");
        Opportunity.Insert(true);
        Opportunity.StartActivateFirstStage();
        exit(false);
    end;
}