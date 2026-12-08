using Microsoft.Sales.Receivables;
page 50125 "Student Ledger API"
{
    PageType = API;
    Caption = 'Ledger Entry';
    APIPublisher = 'university';
    APIGroup = 'registry';
    APIVersion = 'v1.0';
    EntityName = 'ledgerEntry';
    EntitySetName = 'ledgerEntries';
    SourceTable = "Cust. Ledger Entry";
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
                field(entryNumber; Rec."Entry No.")
                {
                    Caption = 'Entry Number';
                }
                field(postingDate; Rec."Posting Date")
                {
                    Caption = 'Posting Date';
                }
                field(documentType; Rec."Document Type")
                {
                    Caption = 'Document Type';
                }
                field(documentNo; Rec."Document No.")
                {
                    Caption = 'Document No.';
                }
                field(description; Rec.Description)
                {
                    Caption = 'Description';
                }
                field(dueDate; Rec."Due Date")
                {
                    Caption = 'Due Date';
                }
                field(originalAmount; Rec."Original Amt. (LCY)")
                {
                    Caption = 'Original Amount';
                }
                field(remainingAmount; Rec."Remaining Amt. (LCY)")
                {
                    Caption = 'Remaining Amount';
                }
                field(open; Rec.Open)
                {
                    Caption = 'Open';
                }
            }
        }
    }
}