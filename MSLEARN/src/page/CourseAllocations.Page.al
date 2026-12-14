page 50130 "Course Allocations"
{
    Caption = 'Course Allocations';
    PageType = List;
    SourceTable = "Course Allocation";
    ApplicationArea = All;
    UsageCategory = Administration;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("Academic Year Code"; Rec."Academic Year Code")
                {
                    ToolTip = 'Specifies the academic year.';
                }
                field("Course Code"; Rec."Course Code")
                {
                    ToolTip = 'Specifies the course.';
                }
                field("Lecturer ID"; Rec."Lecturer ID")
                {
                    ToolTip = 'Specifies the lecturer who teaches and marks the course.';
                }
                field("Lecturer Name"; Rec."Lecturer Name")
                {
                    ToolTip = 'Specifies the lecturer''s name.';
                }
            }
        }
    }
}