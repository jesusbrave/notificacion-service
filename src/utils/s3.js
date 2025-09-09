import { S3Client, GetObjectCommand } from "@aws-sdk/client-s3";
import { getSignedUrl } from "@aws-sdk/s3-request-presigner";
import { Readable } from "stream";

const s3 = new S3Client({ region: process.env.AWS_REGION });

export const getTemplate = async (key) => {
  try {
    const command = new GetObjectCommand({
      Bucket: process.env.S3_BUCKET, // definido en Terraform como variable de entorno
      Key: key,
    });

    const response = await s3.send(command);

    // Convierte el stream en string
    const streamToString = (stream) =>
      new Promise((resolve, reject) => {
        const chunks = [];
        stream.on("data", (chunk) => chunks.push(chunk));
        stream.on("error", reject);
        stream.on("end", () => resolve(Buffer.concat(chunks).toString("utf-8")));
      });

    return await streamToString(response.Body);
  } catch (err) {
    console.error("Error leyendo plantilla S3:", err);
    throw err;
  }
};
