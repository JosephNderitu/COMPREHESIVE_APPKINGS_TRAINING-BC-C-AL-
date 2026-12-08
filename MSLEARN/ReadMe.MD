### API TEST URLS
1. Companies > `http://joes-roys6489:7048/BC260/api/university/registry/v1.0/companies`
2. Students > `http://joes-roys6489:7048/BC260/api/university/registry/v1.0/companies(2e4016be-6bd3-f111-b771-18cc18b7151e)/student`
3. Students + units > `http://joes-roys6489:7048/BC260/api/university/registry/v1.0/companies(2e4016be-6bd3-f111-b771-18cc18b7151e)/student?$filter=number%20eq%20%27STU-0001%27&$expand=enrolments`
4. invoice and payment > `http://joes-roys6489:7048/BC260/api/university/registry/v1.0/companies(2e4016be-6bd3-f111-b771-18cc18b7151e)/financeSummaries?$filter=number eq 'STU-0001'&$expand=ledgerEntries`