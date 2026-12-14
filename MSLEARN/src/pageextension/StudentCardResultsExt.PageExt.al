pageextension 50115 "Student Card Results Ext" extends "Student Card"
{
    layout
    {
        addafter(Enrollment)
        {
            group(StudentResults)
            {
                Caption = 'Results';

                field("Credits Attempted"; Rec."Credits Attempted")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the credit hours of all units with a final result.';
                }
                field("Credits Earned"; Rec."Credits Earned")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the credit hours of the units the student has passed.';
                }
                field(GpaField; Gpa)
                {
                    ApplicationArea = All;
                    Caption = 'GPA';
                    DecimalPlaces = 2 : 2;
                    Editable = false;
                    ToolTip = 'Specifies the grade point average: quality points divided by credits attempted.';
                }
            }
        }
    }

    actions
    {
        addlast(Processing)
        {
            action(OpenResults)
            {
                ApplicationArea = All;
                Caption = 'Results';
                ToolTip = 'Opens the student''s enrolments with their marks and grades.';
                RunObject = page StudentCourseList;
                RunPageLink = "Student No." = field("No.");
            }
        }
    }

    var
        Gpa: Decimal;

    trigger OnAfterGetCurrRecord()
    var
        GradingMgt: Codeunit "Grading Mgt";
    begin
        Gpa := GradingMgt.CalcGpa(Rec);
    end;
}