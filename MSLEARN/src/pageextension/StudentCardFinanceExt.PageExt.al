using Microsoft.Sales.Customer;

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
        }
    }

    var
        CreatedMsg: Label 'Customer %1 has been created from the student record.';
}