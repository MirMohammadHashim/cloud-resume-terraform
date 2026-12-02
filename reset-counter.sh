aws dynamodb delete-item --table-name resume-dev-counter --key '{"id":{"S":"visitors"}}' --region ap-southeast-2
echo "Counter reset"