using Microsoft.Sales.Customer;
using Microsoft.Sales.Document;
using Microsoft.Sales.History;
using Microsoft.Sales.Receivables;

pageextension 50114 "Student Card Finance Ext" extends "Student Card"
{
    layout
    {
        addafter(Enrollment)
        {
            group(StudentFinance)
            {
                Caption = 'Finance';

                field("Programme Code"; Rec."Programme Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the programme the student is registered for. It decides which fee structure applies.';
                }
                field("Customer No."; Rec."Customer No.")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the customer record that holds the student''s fees and payments.';
                }
                field("Fee Balance"; Rec."Fee Balance")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies what the student currently owes.';
                }
                field("Fee Total Invoiced"; Rec."Fee Total Invoiced")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the total of all fee invoices posted for the student.';
                }
                field("Fee Total Paid"; Rec."Fee Total Paid")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the total of all payments received from the student.';
                }
            }
        }
    }

    actions
    {
        addlast(Processing)
        {
            action(CreateCustomer)
            {
                ApplicationArea = All;
                Caption = 'Create Customer';
                ToolTip = 'Creates the customer record for this student, using the student customer template.';
                Enabled = Rec."Customer No." = '';

                trigger OnAction()
                var
                    FinanceMgt: Codeunit "Student Finance Mgt";
                    CustomerNo: Code[20];
                begin
                    CustomerNo := FinanceMgt.CreateCustomer(Rec);
                    CurrPage.Update(false);
                    Message(CreatedMsg, CustomerNo);
                end;
            }
            action(OpenCustomer)
            {
                ApplicationArea = All;
                Caption = 'Open Customer';
                ToolTip = 'Opens the customer card for this student.';
                Enabled = Rec."Customer No." <> '';
                RunObject = page "Customer Card";
                RunPageLink = "No." = field("Customer No.");
            }
            action(CreateFeeQuote)
            {
                ApplicationArea = All;
                Caption = 'Create Fee Quote';
                ToolTip = 'Creates a sales quote for the student from the approved fee structure of their programme.';
                Enabled = Rec."Customer No." <> '';

                trigger OnAction()
                var
                    AcademicYear: Record "Academic Year";
                    FeeMgt: Codeunit "Student Fee Mgt";
                    QuoteNo: Code[20];
                begin
                    AcademicYear.SetRange(Blocked, false);
                    if Page.RunModal(Page::"Academic Year List", AcademicYear) <> Action::LookupOK then
                        exit;

                    QuoteNo := FeeMgt.CreateFeeQuote(Rec, AcademicYear.Code);
                    Message(QuoteCreatedMsg, QuoteNo, AcademicYear.Code);
                end;
            }
            group(FeeDocuments)
            {
                Caption = 'Fee Documents';

                action(FeeQuotes)
                {
                    ApplicationArea = All;
                    Caption = 'Fee Quotes';
                    ToolTip = 'Shows the fee quotes of this student.';
                    RunObject = page "Sales Quotes";
                    RunPageLink = "Student No." = field("No.");
                }
                action(FeeOrders)
                {
                    ApplicationArea = All;
                    Caption = 'Fee Orders';
                    ToolTip = 'Shows the fee orders of this student.';
                    RunObject = page "Sales Order List";
                    RunPageLink = "Student No." = field("No.");
                }
                action(FeeInvoices)
                {
                    ApplicationArea = All;
                    Caption = 'Fee Invoices';
                    ToolTip = 'Shows the posted fee invoices of this student.';
                    RunObject = page "Posted Sales Invoices";
                    RunPageLink = "Student No." = field("No.");
                }
                action(LedgerEntries)
                {
                    ApplicationArea = All;
                    Caption = 'Ledger Entries';
                    ToolTip = 'Shows the student''s customer ledger entries.';
                    Enabled = Rec."Customer No." <> '';
                    RunObject = page "Customer Ledger Entries";
                    RunPageLink = "Customer No." = field("Customer No.");
                }
            }
        }
    }

    var
        CreatedMsg: Label 'Customer %1 has been created from the student record.';
        QuoteCreatedMsg: Label 'Fee quote %1 has been created for academic year %2.';
}