codeunit 50101 "Student Portal API"
{
    var
        WrongCurrentTxt: Label 'The current password is incorrect.';

    procedure ValidateLogin(username: Text; password: Text): Text
    var
        Student: Record Student;
        PortalMgt: Codeunit "Student Portal Mgt";
        Result: JsonObject;
        ResultText: Text;
    begin
        if (username = '') or (password = '') then
            exit('');

        Student.SetRange("Portal Username", CopyStr(username, 1, MaxStrLen(Student."Portal Username")));
        if not Student.FindFirst() then
            exit('');
        if (not Student."Portal Enabled") or PortalMgt.IsLocked(Student) then
            exit('');

        if not PortalMgt.VerifyPassword(Student, password) then begin
            PortalMgt.RegisterFailure(Student);
            exit('');
        end;

        PortalMgt.RegisterSuccess(Student);

        Result.Add('studentNo', Student."No.");
        Result.Add('mustChange', Student."Portal Password Must Change");
        Result.WriteTo(ResultText);
        exit(ResultText);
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
        if (not Student."Portal Enabled") or PortalMgt.IsLocked(Student) then
            exit(Reply(false, WrongCurrentTxt));

        if not PortalMgt.VerifyPassword(Student, oldPassword) then begin
            PortalMgt.RegisterFailure(Student);
            exit(Reply(false, WrongCurrentTxt));
        end;

        if not PortalMgt.ChangePassword(Student, newPassword, ErrorText) then
            exit(Reply(false, ErrorText));

        exit(Reply(true, ''));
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