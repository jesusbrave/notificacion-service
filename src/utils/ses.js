import { SESClient, SendEmailCommand } from "@aws-sdk/client-ses";

const ses = new SESClient({ region: process.env.AWS_REGION });

export const sendEmail = async (to, subject, body) => {
  try {
    const command = new SendEmailCommand({
      Destination: {
        ToAddresses: [to],
      },
      Message: {
        Body: {
          Html: {
            Charset: "UTF-8",
            Data: body,
          },
        },
        Subject: {
          Charset: "UTF-8",
          Data: subject,
        },
      },
      Source: process.env.SES_SOURCE_EMAIL, // configurado en Terraform
    });

    await ses.send(command);
    console.log(`Email enviado a ${to}`);
  } catch (err) {
    console.error("Error enviando correo con SES:", err);
    throw err;
  }
};
