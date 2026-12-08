using Microsoft.Sales.Customer;
using Microsoft.Sales.Receivables;

tableextension 50100 "Student Finance Ext" extends Student
{
    fields
    {
        field(50120; "Programme Code"; Code[20])
        {
            Caption = 'Programme Code';
            DataClassification = CustomerContent;
            TableRelation = Programme;

            trigger OnValidate()
            var
                Programme: Record Programme;
            begin
                if "Programme Code" = '' then
                    exit;
                Programme.Get("Programme Code");
                Programme.TestField(Blocked, false);
            end;
        }
        field(50121; "Customer No."; Code[20])
        {
            Caption = 'Customer No.';
            DataClassification = CustomerContent;
            TableRelation = Customer;
            Editable = false;
        }
        field(50122; "Fee Balance"; Decimal)
        {
            Caption = 'Fee Balance';
            fieldClass = FlowField;
            CalcFormula = sum("Detailed Cust. Ledg. Entry"."Amount (LCY)" where("Customer No." = field("Customer No.")));
            Editable = false;
            DecimalPlaces = 2 : 2;
        }
        field(50123; "Fee Total Invoiced"; Decimal)
        {
            Caption = 'Fee Total Invoiced';
            fieldClass = FlowField;
            CalcFormula = sum("Detailed Cust. Ledg. Entry"."Debit Amount (LCY)" where("Customer No." = field("Customer No."), "Entry Type" = const("Initial Entry"), "Document Type" = const(Invoice)));
            Editable = false;
            DecimalPlaces = 2 : 2;
        }
        field(50124; "Fee Total Paid"; Decimal)
        {
            Caption = 'Fee Total Paid';
            fieldClass = FlowField;
            CalcFormula = sum("Detailed Cust. Ledg. Entry"."Credit Amount (LCY)" where("Customer No." = field("Customer No."), "Entry Type" = const("Initial Entry"), "Document Type" = const(Payment)));
            Editable = false;
            DecimalPlaces = 2 : 2;
        }
    }
}