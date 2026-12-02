pageextension 50113 StudentCardPortalExtension extends "Student Card"
{
    layout
    {
        // Add changes to page layout here
        addlast(Content)
        {
            group(StudentPortal)
            {
                Caption = 'Student Portal';
                field("Portal Username"; Rec."Portal Username")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the username the student uses to log in to the student portal.';
                }
                field("Portal Enabled"; Rec."Portal Enabled")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether the student can log in to the student portal.';
                }
                field("Portal Password Must Change"; Rec."Portal Password Must Change")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies that the student must choose a new password at the next login.';
                }
                field("Portal Failed Attempts"; Rec."Portal Failed Attempts")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies how many wrong passwords were entered since the last successful login.';
                }
                field("Portal Locked Until"; Rec."Portal Locked Until")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies until when the portal account is locked after too many wrong passwords.';
                }
                field("Portal Last Login"; Rec."Portal Last Login")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies when the student last signed in to the portal.';
                }
                field("Portal Last Failed Login"; Rec."Portal Last Failed Login")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies when a wrong password was last entered for this account.';
                }
            }
        }
    }
    actions
    {
        addlast(Processing)
        {
            action(SetPortalPassword)
            {
                ApplicationArea = All;
                Caption = 'Set Portal Password';
                ToolTip = 'Generates a new portal password for the student and shows it once.';

                trigger OnAction()
                var
                    PortalMgt: Codeunit "Student Portal Mgt";
                    NewPassword: Text;
                begin
                    Rec.TestField("Portal Username");
                    if not Confirm(ConfirmQst, false, Rec."Portal Username") then
                        exit;

                    NewPassword := PortalMgt.SetInitialPassword(Rec);
                    CurrPage.Update(false);
                    Message(PasswordMsg, Rec."Portal Username", NewPassword);
                end;
            }
            action(UnlockPortalAccount)
            {
                ApplicationArea = All;
                Caption = 'Unlock Portal Account';
                ToolTip = 'Clears the failed login attempts and any lockout.';

                trigger OnAction()
                var
                    PortalMgt: Codeunit "Student Portal Mgt";
                begin
                    PortalMgt.Unlock(Rec);
                    CurrPage.Update(false);
                    Message(UnlockedMsg);
                end;
            }
        }
    }

    var
        ConfirmQst: Label 'Set a new portal password for %1? Any existing password will stop working.';
        PasswordMsg: Label 'Portal password for %1: %2\Give it to the student now. It is shown only once, and the student must change it at first login.';
        UnlockedMsg: Label 'The portal account has been unlocked.';
}