page 50129 "University Staff"
{
    Caption = 'University Staff';
    PageType = List;
    SourceTable = "University Staff";
    ApplicationArea = All;
    UsageCategory = Administration;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("User ID"; Rec."User ID")
                {
                    ToolTip = 'Specifies the Business Central user ID, in the form shown by the Add Me action.';
                }
                field(Name; Rec.Name)
                {
                    ToolTip = 'Specifies the staff member''s name.';
                }
                field("Is Lecturer"; Rec."Is Lecturer")
                {
                    ToolTip = 'Specifies whether the person may enter marks for courses allocated to them.';
                }
                field("Is Registrar"; Rec."Is Registrar")
                {
                    ToolTip = 'Specifies whether the person may approve or reject results.';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(AddMe)
            {
                ApplicationArea = All;
                Caption = 'Add Me';
                ToolTip = 'Adds your own user ID, in exactly the form the system checks.';

                trigger OnAction()
                begin
                    if not Rec.Get(UserId()) then begin
                        Rec.Init();
                        Rec."User ID" := CopyStr(UserId(), 1, MaxStrLen(Rec."User ID"));
                        Rec.Insert();
                    end;
                    CurrPage.Update(false);
                end;
            }
        }
    }
}