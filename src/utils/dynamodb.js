import { DynamoDBClient } from "@aws-sdk/client-dynamodb";
import { DynamoDBDocumentClient, PutCommand } from "@aws-sdk/lib-dynamodb";

const ddb = new DynamoDBClient({ region: process.env.AWS_REGION });
const docClient = DynamoDBDocumentClient.from(ddb);

export const saveLog = async (log) => {
  try {
    const command = new PutCommand({
      TableName: process.env.DYNAMODB_TABLE,
      Item: {
        ...log,
        createdAt: new Date().toISOString(),
      },
    });

    await docClient.send(command);
    console.log("Log guardado en DynamoDB:", log);
  } catch (err) {
    console.error("Error guardando log en DynamoDB:", err);
    throw err;
  }
};
