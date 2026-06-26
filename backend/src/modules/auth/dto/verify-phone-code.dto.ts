import { Matches } from "class-validator";

export class VerifyPhoneCodeDto {
  @Matches(/^\+[1-9]\d{7,14}$/, {
    message: "phone deve essere in formato internazionale (+39...)",
  })
  phone!: string;

  @Matches(/^\d{4,8}$/, { message: "code non valido" })
  code!: string;
}
