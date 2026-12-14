using Microsoft.Sales.Document;

table 50108 "University Cue"
{
    Caption = 'University Cue';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            Caption = 'Primary Key';
        }
        field(2; "Active Students"; Integer)
        {
            Caption = 'Active Students';
            FieldClass = FlowField;
            CalcFormula = count(Student where(Status = const(Active)));
            Editable = false;
        }
        field(3; "Applicants"; Integer)
        {
            Caption = 'Applicants';
            FieldClass = FlowField;
            CalcFormula = count(Student where(Status = const(Applicant)));
            Editable = false;
        }
        field(4; "Suspended Students"; Integer)
        {
            Caption = 'Suspended Students';
            FieldClass = FlowField;
            CalcFormula = count(Student where(Status = const(Suspended)));
            Editable = false;
        }
        field(5; "Students Without Fee Account"; Integer)
        {
            Caption = 'Students Without a Fee Account';
            FieldClass = FlowField;
            CalcFormula = count(Student where("Customer No." = const('')));
            Editable = false;
        }
        field(6; "Draft Fee Structures"; Integer)
        {
            Caption = 'Draft Fee Structures';
            FieldClass = FlowField;
            CalcFormula = count("Fee Structure Header" where(Status = const(Draft)));
            Editable = false;
        }
        field(7; "Open Fee Quotes"; Integer)
        {
            Caption = 'Open Fee Quotes';
            FieldClass = FlowField;
            CalcFormula = count("Sales Header" where("Document Type" = const(Quote), "Student No." = filter(<> '')));
            Editable = false;
        }
        field(8; "Fee Orders to Post"; Integer)
        {
            Caption = 'Fee Orders to Post';
            FieldClass = FlowField;
            CalcFormula = count("Sales Header" where("Document Type" = const(Order), "Student No." = filter(<> '')));
            Editable = false;
        }
        field(9; "Portal Accounts Enabled"; Integer)
        {
            Caption = 'Portal Accounts Enabled';
            FieldClass = FlowField;
            CalcFormula = count(Student where("Portal Enabled" = const(true)));
            Editable = false;
        }
        field(10; "Results Pending Approval"; Integer)
        {
            Caption = 'Results Pending Approval';
            FieldClass = FlowField;
            CalcFormula = count(StudentCourseTable where("Result Status" = const("Pending Approval")));
            Editable = false;
        }
        field(11; "Supplementary Pending"; Integer)
        {
            Caption = 'Supplementary Pending Approval';
            FieldClass = FlowField;
            CalcFormula = count(StudentCourseTable where("Result Status" = const("Supplementary Pending")));
            Editable = false;
        }
    }
    keys
    {
        Key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }
}