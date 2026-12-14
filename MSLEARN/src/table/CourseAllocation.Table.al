table 50111 "Course Allocation"
{
    Caption = 'Course Allocation';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Academic Year Code"; Code[10])
        {
            Caption = 'Academic Year';
            NotBlank = true;
            TableRelation = "Academic Year";
        }
        field(2; "Course Code"; Code[20])
        {
            Caption = 'Course Code';
            NotBlank = true;
            TableRelation = CourseTable;
        }
        field(3; "Lecturer ID"; Code[50])
        {
            Caption = 'Lecturer';
            NotBlank = true;
            TableRelation = "University Staff"."User ID" where("Is Lecturer" = const(true));
        }
        field(4; "Lecturer Name"; Text[100])
        {
            Caption = 'Lecturer Name';
            FieldClass = FlowField;
            CalcFormula = lookup("University Staff".Name where("User ID" = field("Lecturer ID")));
            Editable = false;
        }
    }

    keys
    {
        key(PK; "Academic Year Code", "Course Code", "Lecturer ID")
        {
            Clustered = true;
        }
    }
}