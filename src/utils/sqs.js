import { SQSClient, SendMessageCommand } from "@aws-sdk/client-sqs";

const sqs = new SQSClient({ region: process.env.AWS_REGION });

export const sendMessage = async (queueUrl, message) => {
  try {
    const command = new SendMessageCommand({
      QueueUrl: queueUrl,
      MessageBody: JSON.stringify(message),
    });
    await sqs.send(command);
    console.log("Mensaje enviado a SQS:", message);
  } catch (err) {
    console.error("Error enviando mensaje a SQS:", err);
    throw err;
  }
};
