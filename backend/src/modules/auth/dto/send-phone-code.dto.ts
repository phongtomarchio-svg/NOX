import { Matches } from "class-validator";

export class SendPhoneCodeDto {
  @Matches(/^\+[1-9]\d{7,14}$/, {
    message: "phone deve essere in formato internazionale (+39...)",
  })
  phone!: string;
}
