using System.Security.Encryption;

codeunit 50100 "Student Portal Mgt"
{
    Access = Internal;

    var
        TooShortErr: Label 'The new password must be at least %1 characters long.';
        NeedLetterAndDigitErr: Label 'The new password must contain at least one letter and one number.';
        SameAsOldErr: Label 'The new password must be different from the current one.';
        SameAsUsernameErr: Label 'The new password must not be the same as your username.';

    procedure SetInitialPassword(var Student: Record Student): Text
    var
        Password: Text;
    begin
        Student.TestField("Portal Username");
        Password := NewToken(12);
        StorePassword(Student, Password);
        Student."Portal Password Must Change" := true;
        Student."Portal Failed Attempts" := 0;
        Student."Portal Locked Until" := 0DT;
        Student.Modify(true);
        exit(Password);
    end;

    procedure VerifyPassword(Student: Record Student; Password: Text): Boolean
    begin
        if (Student."Portal Password Hash" = '') or (Password = '') then
            exit(false);
        exit(Student."Portal Password Hash" = ComputeHash(Student."Portal Password Salt", Password));
    end;

    procedure IsLocked(Student: Record Student): Boolean
    begin
        exit((Student."Portal Locked Until" <> 0DT) and (Student."Portal Locked Until" > CurrentDateTime()));
    end;

    procedure RemainingLockMinutes(Student: Record Student): Integer
    var
        Remaining: BigInteger;
    begin
        if not IsLocked(Student) then
            exit(0);
        Remaining := Student."Portal Locked Until" - CurrentDateTime();
        exit((Remaining + 59999) div 60000);
    end;

    procedure RegisterFailure(var Student: Record Student)
    begin
        Student.Get(Student."No.");
        Student."Portal Failed Attempts" += 1;
        Student."Portal Last Failed Login" := CurrentDateTime();
        if Student."Portal Failed Attempts" >= MaxFailedAttempts() then begin
            Student."Portal Locked Until" := CurrentDateTime() + LockoutMinutes() * 60000;
            Student."Portal Failed Attempts" := 0;
        end;
        Student.Modify();
    end;

    procedure RegisterSuccess(var Student: Record Student)
    begin
        Student."Portal Failed Attempts" := 0;
        Student."Portal Locked Until" := 0DT;
        Student."Portal Last Login" := CurrentDateTime();
        Student.Modify();
    end;

    procedure Unlock(var Student: Record Student)
    begin
        Student."Portal Failed Attempts" := 0;
        Student."Portal Locked Until" := 0DT;
        Student.Modify();
    end;

    procedure ChangePassword(var Student: Record Student; NewPassword: Text; var ErrorText: Text): Boolean
    begin
        ErrorText := CheckPasswordPolicy(Student, NewPassword);
        if ErrorText <> '' then
            exit(false);

        StorePassword(Student, NewPassword);
        Student."Portal Password Must Change" := false;
        Student.Modify();
        exit(true);
    end;

    local procedure CheckPasswordPolicy(Student: Record Student; NewPassword: Text): Text
    begin
        if StrLen(NewPassword) < MinPasswordLength() then
            exit(StrSubstNo(TooShortErr, MinPasswordLength()));
        if not HasLetterAndDigit(NewPassword) then
            exit(NeedLetterAndDigitErr);
        if UpperCase(NewPassword) = UpperCase(Student."Portal Username") then
            exit(SameAsUsernameErr);
        if ComputeHash(Student."Portal Password Salt", NewPassword) = Student."Portal Password Hash" then
            exit(SameAsOldErr);
        exit('');
    end;

    local procedure HasLetterAndDigit(Value: Text): Boolean
    var
        i: Integer;
        c: Char;
        HasLetter: Boolean;
        HasDigit: Boolean;
    begin
        for i := 1 to StrLen(Value) do begin
            c := Value[i];
            if c in ['a' .. 'z', 'A' .. 'Z'] then
                HasLetter := true;
            if c in ['0' .. '9'] then
                HasDigit := true;
        end;
        exit(HasLetter and HasDigit);
    end;

    local procedure StorePassword(var Student: Record Student; Password: Text)
    var
        Salt: Text;
    begin
        Salt := NewToken(32);
        Student."Portal Password Salt" := CopyStr(Salt, 1, MaxStrLen(Student."Portal Password Salt"));
        Student."Portal Password Hash" := CopyStr(ComputeHash(Salt, Password), 1, MaxStrLen(Student."Portal Password Hash"));
    end;

    local procedure ComputeHash(Salt: Text; Password: Text): Text
    var
        CryptographyManagement: Codeunit "Cryptography Management";
        HashAlgorithmType: Option MD5,SHA1,SHA256,SHA384,SHA512;
    begin
        exit(CryptographyManagement.GenerateHash(Salt + Password, HashAlgorithmType::SHA256));
    end;

    local procedure NewToken(Length: Integer): Text
    begin
        exit(CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, Length));
    end;

    local procedure MinPasswordLength(): Integer
    begin
        exit(10);
    end;

    local procedure MaxFailedAttempts(): Integer
    begin
        exit(5);
    end;

    local procedure LockoutMinutes(): Integer
    begin
        exit(15);
    end;
}