page 50109 "Grade Bands"
{
    Caption = 'Grade Bands';
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Administration;
    SourceTable = "Grade Band";

    layout
    {
        area(Content)
        {
            repeater(GroupName)
            {
                field("Min Mark"; Rec."Min Mark")
                {
                    Tooltip = 'specifies the lowest mark that earns this grade.';
                }
                field(Grade; Rec.Grade)
                {
                    Tooltip = 'specifies the grade earned for this mark.';
                }
                field(Description; Rec.Description)
                {
                    Tooltip = 'specifies the description of this grade.';
                }
                field("Grade Points"; Rec."Grade Points")
                {
                    Tooltip = 'specifies the grade points earned for this grade.';
                }
                field(Passed; Rec.Passed)
                {
                    Tooltip = 'specifies whether this grade is a passing grade.';
                }
            }
        }
        area(Factboxes)
        {

        }
    }
}