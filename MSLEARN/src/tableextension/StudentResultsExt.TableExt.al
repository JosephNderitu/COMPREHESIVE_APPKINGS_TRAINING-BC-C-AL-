tableextension 50105 "Student Results Ext" extends Student
{
    fields
    {
        field(50140; "Credits Attempted"; Integer)
        {
            Caption = 'Credits Attempted';
            FieldClass = FlowField;
            CalcFormula = sum(StudentCourseTable."Credit Hours" where("Student No." = field("No."), "Result Status" = const(Final)));
            Editable = false;
        }
        field(50141; "Credits Earned"; Integer)
        {
            Caption = 'Credits Earned';
            FieldClass = FlowField;
            CalcFormula = sum(StudentCourseTable."Credit Hours" where("Student No." = field("No."), "Result Status" = const(Final), Passed = const(true)));
            Editable = false;
        }
        field(50142; "Quality Points Total"; Decimal)
        {
            Caption = 'Quality Points Total';
            FieldClass = FlowField;
            CalcFormula = sum(StudentCourseTable."Quality Points" where("Student No." = field("No."), "Result Status" = const(Final)));
            Editable = false;
            DecimalPlaces = 0 : 2;
        }
    }
}