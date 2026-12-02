codeunit 50101 "Student Portal API"
{
    var
        WrongCurrentTxt: Label 'The current password is incorrect.';
        LockedTxt: Label 'This account is temporarily locked. Try again in %1 minute(s), or contact the registrar''s office.';

    procedure ValidateLogin(username: Text; password: Text): Text
    var
        Student: Record Student;
        PortalMgt: Codeunit "Student Portal Mgt";
    begin
        if (username = '') or (password = '') then
            exit(LoginReply('invalid', '', false, 0));

        Student.SetRange("Portal Username", CopyStr(username, 1, MaxStrLen(Student."Portal Username")));
        if not Student.FindFirst() then
            exit(LoginReply('invalid', '', false, 0));
        if not Student."Portal Enabled" then
            exit(LoginReply('invalid', '', false, 0));
        if PortalMgt.IsLocked(Student) then
            exit(LoginReply('locked', '', false, PortalMgt.RemainingLockMinutes(Student)));

        if not PortalMgt.VerifyPassword(Student, password) then begin
            PortalMgt.RegisterFailure(Student);
            if PortalMgt.IsLocked(Student) then
                exit(LoginReply('locked', '', false, PortalMgt.RemainingLockMinutes(Student)));
            exit(LoginReply('invalid', '', false, 0));
        end;

        PortalMgt.RegisterSuccess(Student);
        exit(LoginReply('ok', Student."No.", Student."Portal Password Must Change", 0));
    end;

    procedure ChangePassword(username: Text; oldPassword: Text; newPassword: Text): Text
    var
        Student: Record Student;
        PortalMgt: Codeunit "Student Portal Mgt";
        ErrorText: Text;
    begin
        if (username = '') or (oldPassword = '') or (newPassword = '') then
            exit(Reply(false, 'Fill in all the fields.'));

        Student.SetRange("Portal Username", CopyStr(username, 1, MaxStrLen(Student."Portal Username")));
        if not Student.FindFirst() then
            exit(Reply(false, WrongCurrentTxt));
        if not Student."Portal Enabled" then
            exit(Reply(false, WrongCurrentTxt));
        if PortalMgt.IsLocked(Student) then
            exit(Reply(false, LockedText(Student)));

        if not PortalMgt.VerifyPassword(Student, oldPassword) then begin
            PortalMgt.RegisterFailure(Student);
            if PortalMgt.IsLocked(Student) then
                exit(Reply(false, LockedText(Student)));
            exit(Reply(false, WrongCurrentTxt));
        end;

        if not PortalMgt.ChangePassword(Student, newPassword, ErrorText) then
            exit(Reply(false, ErrorText));

        exit(Reply(true, ''));
    end;

    local procedure LockedText(Student: Record Student): Text
    var
        PortalMgt: Codeunit "Student Portal Mgt";
    begin
        exit(StrSubstNo(LockedTxt, PortalMgt.RemainingLockMinutes(Student)));
    end;

    local procedure LoginReply(Status: Text; StudentNo: Text; MustChange: Boolean; Minutes: Integer): Text
    var
        Result: JsonObject;
        ResultText: Text;
    begin
        Result.Add('status', Status);
        Result.Add('studentNo', StudentNo);
        Result.Add('mustChange', MustChange);
        Result.Add('minutes', Minutes);
        Result.WriteTo(ResultText);
        exit(ResultText);
    end;

    local procedure Reply(Ok: Boolean; ErrorText: Text): Text
    var
        Result: JsonObject;
        ResultText: Text;
    begin
        Result.Add('ok', Ok);
        Result.Add('error', ErrorText);
        Result.WriteTo(ResultText);
        exit(ResultText);
    end;
}