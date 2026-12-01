import { DynamoDBClient } from '@aws-sdk/client-dynamodb';
import {
  DynamoDBDocument,
  DynamoDBDocumentClient,
} from '@aws-sdk/lib-dynamodb';
import { awsCredentialsProvider } from '@vercel/oidc-aws-credentials-provider';

// Vercel 上では AWS_ROLE_ARN を設定し、Vercel OIDC トークンでロールを引き受ける
// (長期アクセスキー不要)。未設定のときは AWS SDK の既定の認証情報チェーン
// (ローカルの AWS プロファイルなど) を使う。
const roleArn = process.env.AWS_ROLE_ARN;

export const ddbClient = new DynamoDBClient({
  region: process.env.AWS_REGION,
  ...(roleArn
    ? {
        credentials: awsCredentialsProvider({
          roleArn,
          clientConfig: { region: process.env.AWS_REGION },
        }),
      }
    : {}),
});

export const ddbDocument = DynamoDBDocument.from(ddbClient);

export const docClient = DynamoDBDocumentClient.from(ddbClient);
