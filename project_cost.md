# Insight-Agent Project Cost Analysis

## AWS Free Tier Services

The following AWS services used in this project are covered by AWS Free Tier:

- **AWS Lambda**: 1 million requests/month + 400,000 GB-seconds compute time
- **Amazon ECR**: 500 MB storage free for 12 months
- **API Gateway**: 1 million API calls/month for 12 months
- **IAM & OIDC**: Free
- **CloudWatch Logs**: 5 GB/month free

## Expected Costs for MVP Usage

Your project will likely stay **completely free** for development and testing because:

1. **Lambda**: With scale-to-zero and minimal traffic, you'll stay well under the 1M request limit
2. **ECR**: Your Docker images (~200-300MB each) fit easily in 500MB free storage
3. **API Gateway**: Light testing traffic stays under 1M calls/month
4. **GitHub Actions**: Uses your GitHub minutes, not AWS build minutes

## Potential Charges (Only if Free Tier Exceeded)

- **Lambda**: $0.20 per 1M requests + $0.0000166667 per GB-second after free tier
- **API Gateway**: $1.00 per million API calls after free tier
- **ECR**: $0.10/GB/month after 500MB
- **Data Transfer**: $0.09/GB for data leaving AWS (minimal for API responses)

## Example Monthly Costs (Post Free Tier)

For 100K requests/month:
- **Lambda**: ~$2.00 (requests + compute)
- **API Gateway**: ~$0.10
- **ECR**: ~$0.50 (storage)
- **Total**: ~$2.60/month

## Cost Monitoring Recommendations

1. **Enable billing alerts** at $1-5 thresholds in AWS Console
2. **Use AWS Pricing Calculator** for future estimates: https://calculator.aws
3. **Monitor usage** in AWS Cost Explorer
4. **Set up budgets** with email notifications
5. **Review monthly** billing reports for any unexpected charges

## Bottom Line

For an MVP with light testing and development usage, you should incur **$0 monthly costs** during the first 12 months. After free tier expiration, expect ~$2-5/month for moderate usage.