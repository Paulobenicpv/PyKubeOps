import os, time
import boto3
from typing import Optional

AWS_REGION = os.getenv("AWS_REGION", "us-east-1")

def s3_client():
    return boto3.client("s3", region_name=AWS_REGION)

def dynamo_client():
    return boto3.client("dynamodb", region_name=AWS_REGION)

def check_s3(bucket: str, key: str = "health.txt") -> bool:
    try:
        s3 = s3_client()
        s3.put_object(Bucket=bucket, Key=key, Body=b"ok", ContentType="text/plain")
        resp = s3.head_object(Bucket=bucket, Key=key)
        return "ContentLength" in resp
    except Exception as e:
        return False

def check_dynamo(table: str) -> bool:
    try:
        ddb = dynamo_client()
        ddb.describe_table(TableName=table)
        return True
    except Exception:
        return False
