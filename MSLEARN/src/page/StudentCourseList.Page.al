page 50115 StudentCourseList
{
    Caption = 'Student Enrollments';
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = StudentCourseTable;

    layout
    {
        area(Content)
        {
            repeater(GroupName)
            {
                field("Student No."; Rec."Student No.")
                {
                    ToolTip = 'Specifies the student.';
                }
                field("Course Code"; Rec."Course Code")
                {
                    ToolTip = 'Specifies the course.';
                }
                field("Course Title"; Rec."Course Title")
                {
                    ToolTip = 'Specifies the title of the course.';
                }
                field("Academic Year"; Rec."Academic Year")
                {
                    ToolTip = 'Specifies the academic year, for example 2026/2027.';
                }
                field("Enrollment Status"; Rec."Enrollment Status")
                {
                    ToolTip = 'Specifies whether the student is enrolled, has completed, or has dropped the course.';
                }
                field("Enrollment Date"; Rec."Enrollment Date")
                {
                    ToolTip = 'Specifies when the student enrolled.';
                }
                field(Mark; Rec.Mark)
                {
                    ToolTip = 'Specifies the mark out of 100. Entering a mark sets the grade.';
                }
                field(Grade; Rec.Grade)
                {
                    ToolTip = 'Specifies the grade given by the grade scale.';
                }
                field("Grade Points"; Rec."Grade Points")
                {
                    ToolTip = 'Specifies the grade points for the grade.';
                }
                field("Result Status"; Rec."Result Status")
                {
                    ToolTip = 'Specifies whether the result is not marked, provisional or final.';
                }
                field("Supplementary Mark"; Rec."Supplementary Mark")
                {
                    ToolTip = 'Specifies the supplementary exam mark. Only a failed unit can have one.';
                }
                field("Supplementary Grade"; Rec."Supplementary Grade")
                {
                    ToolTip = 'Specifies the grade the supplementary mark earns, after any cap.';
                }
            }
        }
        area(Factboxes)
        {

        }
    }

    actions
    {
        area(Processing)
        {
            action(SendForApproval)
            {
                ApplicationArea = All;
                Caption = 'Send for Approval';
                ToolTip = 'Sends the selected marked results to the registrar for approval.';
                Visible = ShowLecturerActions;

                trigger OnAction()
                var
                    Line: Record StudentCourseTable;
                    GradingMgt: Codeunit "Grading Mgt";
                    Done: Integer;
                begin
                    CurrPage.SetSelectionFilter(Line);
                    Done := GradingMgt.SendSelected(Line);
                    CurrPage.Update(false);
                    Message(SentMsg, Done);
                end;
            }
            action(ApproveResults)
            {
                ApplicationArea = All;
                Caption = 'Approve Results';
                ToolTip = 'Approves the selected results. Approved results are final and cannot be edited.';
                Visible = ShowRegistrarActions;

                trigger OnAction()
                var
                    Line: Record StudentCourseTable;
                    GradingMgt: Codeunit "Grading Mgt";
                    Done: Integer;
                begin
                    CurrPage.SetSelectionFilter(Line);
                    Done := GradingMgt.ApproveSelected(Line);
                    CurrPage.Update(false);
                    Message(ApprovedMsg, Done);
                end;
            }
            action(RejectResults)
            {
                ApplicationArea = All;
                Caption = 'Reject Results';
                ToolTip = 'Returns the selected results to the lecturer for correction.';
                Visible = ShowRegistrarActions;

                trigger OnAction()
                var
                    Line: Record StudentCourseTable;
                    GradingMgt: Codeunit "Grading Mgt";
                    Done: Integer;
                begin
                    CurrPage.SetSelectionFilter(Line);
                    Done := GradingMgt.RejectSelected(Line);
                    CurrPage.Update(false);
                    Message(RejectedMsg, Done);
                end;
            }
        }
    }

    var
        ShowLecturerActions: Boolean;
        ShowRegistrarActions: Boolean;
        SentMsg: Label '%1 result(s) sent for approval.';
        ApprovedMsg: Label '%1 result(s) approved.';
        RejectedMsg: Label '%1 result(s) rejected.';

    trigger OnOpenPage()
    var
        GradingMgt: Codeunit "Grading Mgt";
    begin
        ShowLecturerActions := GradingMgt.IsLecturer();
        ShowRegistrarActions := GradingMgt.IsRegistrar();
    end;
}