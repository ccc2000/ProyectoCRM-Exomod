page 50204 "DIMA Exomad Customers API"
{
    PageType = API;

    APIPublisher = 'dima';
    APIGroup = 'crm';
    APIVersion = 'v1.0';

    EntityName = 'exomadCustomer';
    EntitySetName = 'exomadCustomers';

    DelayedInsert = true;

    SourceTable = Customer;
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
                field(AccountHolder; Rec.Name)
                {
                    trigger OnValidate()
                    begin
                        RegisterFieldSet(Rec.FieldNo("Name"));
                    end;
                }
                field(CustomerNo; Rec."No.") { Editable = false; }
                field(JobTitle; JobTitle) { }
                field(Email; Rec."E-Mail")
                {
                    trigger OnValidate()
                    begin
                        RegisterFieldSet(Rec.FieldNo("E-Mail"));
                    end;
                }
                field(Phone; Rec."Phone No.")
                {
                    trigger OnValidate()
                    begin
                        RegisterFieldSet(Rec.FieldNo("Phone No."));
                    end;
                }
                field(Country; Rec."Country/Region Code")
                {
                    trigger OnValidate()
                    begin
                        RegisterFieldSet(Rec.FieldNo("Country/Region Code"));
                    end;
                }
                field(Notes; Notes) { }
                field(CustomerType; Rec."Contact Type")
                {
                    trigger OnValidate()
                    begin
                        RegisterFieldSet(Rec.FieldNo("Contact Type"));
                    end;
                }
                field(CustomerTemplateCode; CustomerTemplateCode) { }
                field(companyContactNo; CompanyContactNo) { Editable = false; }
            }
        }
    }

    var
        ContactName: Text[100];
        JobTitle: Text[30];
        ContactEmail: Text[80];
        ContactPhone: Text[30];
        CountryCode: Code[10];
        Notes: Text[2048];
        CompanyContactNo: Code[20];
        PersonContactNo: Code[20];
        CustomerTemplateCode: Code[20];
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

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Contact: Record Contact;
        Customer: Record Customer;
        CustomerNo: Code[20];
        CommentLineContact: Record "Rlshp. Mgt. Comment Line";
        CommentLineCustomer: Record "Comment Line";
        CustomerTemplate: Record "Customer Templ.";
    begin
        // Validaciones
        if not TempFieldSet.Get(Database::Customer, Rec.FieldNo(Name)) then
            Error('accountHolder is required.');

        if not TempFieldSet.Get(Database::Customer, Rec.FieldNo("Contact Type")) then
            Error('CustomerType is required.');

        if not TempFieldSet.Get(Database::Customer, Rec.FieldNo("E-Mail")) then
            Error('Email is required.');

        if not TempFieldSet.Get(Database::Customer, Rec.FieldNo("Phone No.")) then
            Error('Phone is required.');

        if not TempFieldSet.Get(Database::Customer, Rec.FieldNo("Country/Region Code")) then
            Error('Country is required.');

        if CustomerTemplateCode = '' then
            Error('Customer Template is required.');

        if not CustomerTemplate.Get(CustomerTemplateCode) then
            Error('Customer Template %1 not found.', CustomerTemplateCode)
        else
            if CustomerTemplate."Contact Type" <> Rec."Contact Type" then
                Error(
                    'Customer Template %1 is configured for Contact Type %2, but the cliente has Contact Type %3.',
                    CustomerTemplateCode,
                    CustomerTemplate."Contact Type",
                    Rec."Contact Type"
                );

        // Validar duplicados en Contact
        Contact.Reset();
        Contact.SetRange(Name, Rec.Name);

        if Contact.FindFirst() then
            Error(
                'A Contact with the Account Holder name "%1" already exists. Contact No.: %2.',
                Rec.Name,
                Contact."No."
            );

        // Validar duplicados en Customer
        Customer.Reset();
        Customer.SetRange(Name, Rec.Name);
        if Customer.FindFirst() then
            Error(
                'A Customer with the Account Holder name "%1" already exists. Customer No.: %2.',
                Rec.Name,
                Customer."No."
            );

        // Crear Contact Company
        Contact.Reset();
        Contact.Init();
        Contact.Validate(
            Type, Rec."Contact Type");

        Contact.Validate(Name, Rec.Name);
        Contact.Validate(
            "Country/Region Code", Rec."Country/Region Code");
        Contact.Validate("E-Mail", Rec."E-Mail");
        Contact.Validate("Phone No.", Rec."Phone No.");
        Contact.Insert(true);
        Contact.Validate("Job Title", JobTitle);
        Contact.Modify(true);
        CompanyContactNo := Contact."No.";

        CommentLineContact.Init();
        CommentLineContact.Validate("Table Name", CommentLineContact."Table Name"::Contact);
        CommentLineContact.Validate("No.", CompanyContactNo);
        CommentLineContact.Validate("Date", WorkDate());
        CommentLineContact.Validate("Comment", Notes);
        CommentLineContact.Insert(true);

        // Crear Customer desde Contact Company
        CustomerNo :=
            Contact.CreateCustomerFromTemplate(
                CustomerTemplateCode);

        if CustomerNo = '' then
            Error('Customer creation failed.');

        CommentLineCustomer.Init();
        CommentLineCustomer.Validate("Table Name", CommentLineCustomer."Table Name"::Customer);
        CommentLineCustomer.Validate("No.", CustomerNo);
        CommentLineCustomer.Validate("Date", WorkDate());
        CommentLineCustomer.Validate("Comment", Notes);
        CommentLineCustomer.Insert(true);

        // Recuperar Customer creado
        if not Rec.Get(CustomerNo) then
            Error('Customer %1 not found.', CustomerNo);

        exit(false);
    end;
}