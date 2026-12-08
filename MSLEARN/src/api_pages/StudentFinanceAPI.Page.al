page 50126 "Student Finance API"
{
    PageType = API;
    Caption = 'Student Finance';
    APIPublisher = 'university';
    APIGroup = 'registry';
    APIVersion = 'v1.0';
    EntityName = 'financeSummary';
    EntitySetName = 'financeSummaries';
    SourceTable = Student;
    ODataKeyFields = SystemId;
    DelayedInsert = true;
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field(id; Rec.SystemId)
                {
                    Caption = 'Id';
                }
                field(number; Rec."No.")
                {
                    Caption = 'Number';
                }
                field(customerNo; Rec."Customer No.")
                {
                    Caption = 'Customer No.';
                }
                field(balance; Rec."Fee Balance")
                {
                    Caption = 'Balance';
                }
                field(totalInvoiced; Rec."Fee Total Invoiced")
                {
                    Caption = 'Total Invoiced';
                }
                field(totalPaid; Rec."Fee Total Paid")
                {
                    Caption = 'Total Paid';
                }
                part(ledgerEntries; "Student Ledger API")
                {
                    Caption = 'Ledger Entries';
                    EntityName = 'ledgerEntry';
                    EntitySetName = 'ledgerEntries';
                    SubPageLink = "Customer No." = field("Customer No.");
                }
            }
        }
    }
}