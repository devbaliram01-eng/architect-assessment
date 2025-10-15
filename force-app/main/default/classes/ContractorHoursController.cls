public class ContractorHoursController {
	@AuraEnabled(cacheable=true)
     public static List<Map<String, Object>> getContractorHours(Id accountId) {
        List<AggregateResult> results = [SELECT Current_Year_Quarter__c, SUM(CNA_Contract_HRS__c) totalCNA, SUM(LPN_Contract_HRS__c) totalLPN,
                   SUM(RN_Contract_HRS__c) totalRN FROM Payroll_Based_Journal__c
            WHERE Account_Name__c = :accountId
            GROUP BY Current_Year_Quarter__c
            ORDER BY Current_Year_Quarter__c
        ];

		List<Map<String, Object>> data = new List<Map<String, Object>>();
        for (AggregateResult ar : results) {
            data.add(new Map<String, Object>{
                'quarter' => (String) ar.get('Current_Year_Quarter__c'),
                'CNA' => (Decimal) ar.get('totalCNA'),
                'LPN' => (Decimal) ar.get('totalLPN'),
                'RN'  => (Decimal) ar.get('totalRN')
            });
        }
        return data;
    }
}