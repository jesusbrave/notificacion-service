import { receiveMessage, deleteMessage } from "../utils/sqs.js";
import { getTemplate } from "../utils/s3.js";
import { sendEmail } from "../utils/ses.js";
import { saveLog } from "../utils/dynamodb.js";
import Mustache from "mustache";

export const handler = async (event) => {
  console.log("Evento recibido:", JSON.stringify(event, null, 2));

  for (const record of event.Records) {
    try {
      const body = JSON.parse(record.body);
      const { email, templateKey, data } = body;

      // Obtener plantilla de S3
      const template = await getTemplate(templateKey);

      // Renderizar con Mustache
      const message = Mustache.render(template, data);

      // Enviar correo
      await sendEmail(email, "Notificación", message);

      // Guardar en DynamoDB
      await saveLog({ id: record.messageId, email, status: "SENT", data });

      console.log(`Correo enviado a ${email}`);
    } catch (err) {
      console.error("Error procesando mensaje:", err);
      await saveLog({ id: record.messageId, status: "FAILED", error: err.message });
      throw err; // Para que SQS lo reintente y termine en la DLQ si falla
    }
  }
};
