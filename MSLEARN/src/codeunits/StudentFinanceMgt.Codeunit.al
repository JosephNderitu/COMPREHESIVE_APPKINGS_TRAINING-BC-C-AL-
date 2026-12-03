using Microsoft.Sales.Customer;

codeunit 50103 "Student Finance Mgt"
{
    var
        AlreadyLinkedErr: Label 'Student %1 is already linked to customer %2.';
        CustomerExistsErr: Label 'A customer numbered %1 already exists. Link or rename it before creating one for this student.';

    procedure CreateCustomer(var Student: Record Student): Code[20]
    var
        Customer: Record Customer;
        CustomerTempl: Record "Customer Templ.";
        UniSetup: Record "University Setup";
        CustomerTemplMgt: Codeunit "Customer Templ. Mgt.";
    begin
        if Student."Customer No." <> '' then
            Error(AlreadyLinkedErr, Student."No.", Student."Customer No.");

        Student.TestField("Programme Code");
        Student.TestField("First Name");
        Student.TestField("Last Name");

        if Customer.Get(Student."No.") then
            Error(CustomerExistsErr, Student."No.");

        UniSetup.Get();
        UniSetup.TestField("Student Customer Template");
        CustomerTempl.Get(UniSetup."Student Customer Template");

        Customer.Init();
        Customer."No." := Student."No.";
        Customer.Name := CopyStr(Student."First Name" + ' ' + Student."Last Name", 1, MaxStrLen(Customer.Name));
        Customer."E-Mail" := Student."E-Mail";
        Customer."Phone No." := Student."Phone No.";
        Customer.Insert(true);

        CustomerTemplMgt.ApplyCustomerTemplate(Customer, CustomerTempl);

        Student."Customer No." := Customer."No.";
        Student.Modify(true);
        exit(Customer."No.");
    end;
}