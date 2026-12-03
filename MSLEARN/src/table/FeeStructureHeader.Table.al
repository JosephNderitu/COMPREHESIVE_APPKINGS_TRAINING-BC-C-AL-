table 50106 "Fee Structure Header"
{
    Caption = 'Fee Structure';
    DataClassification = CustomerContent;
    LookupPageId = "Fee Structure List";
    DrillDownPageId = "Fee Structure List";

    fields
    {
        field(1; "Programme Code"; Code[20])
        {
            Caption = 'Programme Code';
            NotBlank = true;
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
        field(2; "Academic Year Code"; Code[10])
        {
            Caption = 'Academic Year';
            NotBlank = true;
            TableRelation = "Academic Year";

            trigger OnValidate()
            var
                AcademicYear: Record "Academic Year";
            begin
                if "Academic Year Code" = '' then
                    exit;
                AcademicYear.Get("Academic Year Code");
                AcademicYear.TestField(Blocked, false);
            end;
        }
        field(3; Description; Text[100])
        {
            Caption = 'Description';
        }
        field(4; Status; Enum "Fee Structure Status")
        {
            Caption = 'Status';
            Editable = false;
        }
        field(5; "Approved By"; Code[50])
        {
            Caption = 'Approved By';
            Editable = false;
        }
        field(6; "Approved On"; DateTime)
        {
            Caption = 'Approved On';
            Editable = false;
        }
        field(7; "Programme Name"; Text[100])
        {
            Caption = 'Programme Name';
            FieldClass = FlowField;
            CalcFormula = lookup(Programme.Name where(Code = field("Programme Code")));
            Editable = false;
        }
        field(8; "Total Amount"; Decimal)
        {
            Caption = 'Total Amount';
            FieldClass = FlowField;
            CalcFormula = sum("Fee Structure Line".Amount where("Programme Code" = field("Programme Code"), "Academic Year Code" = field("Academic Year Code")));
            Editable = false;
            DecimalPlaces = 2 : 2;
        }
    }

    keys
    {
        key(PK; "Programme Code", "Academic Year Code")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
        fieldgroup(DropDown; "Programme Code", "Academic Year Code", Description)
        {
        }
    }

    trigger OnDelete()
    var
        FeeLine: Record "Fee Structure Line";
    begin
        TestField(Status, Status::Draft);
        FeeLine.SetRange("Programme Code", "Programme Code");
        FeeLine.SetRange("Academic Year Code", "Academic Year Code");
        FeeLine.DeleteAll(true);
    end;
}