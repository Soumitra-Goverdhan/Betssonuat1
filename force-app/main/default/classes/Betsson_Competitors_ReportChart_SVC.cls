/*
About
------
Description: Service class that contains logic to generate the competitors chart using chartjs.

History
-------
Created : Sep 2025 Jyothirmai M
*/

public with sharing class Betsson_Competitors_ReportChart_SVC {
    
    @AuraEnabled(cacheable=true)
    public static List<KAM_Profile__c> getKamProfiles() {
        return fetchKamProfiles(null);
    }
    
    @AuraEnabled(cacheable=true)
    public static Map<String, Object> getCombinedChartPayload(Date fromDate, Date toDate, String SelectedDateField, List<String> KAM_ProfileIds) {
        Set<Id> profileIds = new Set<Id>();
        if(KAM_ProfileIds == null || KAM_ProfileIds.isEmpty()){
            List<KAM_Profile__c> selectedProfiles = fetchKamProfiles(null); 
             for (KAM_Profile__c kam : selectedProfiles) {
                 if(!kam.API_KAM__c)profileIds.add(kam.Id);
            }
        }
        else{
            for (String pId : KAM_ProfileIds) {
                profileIds.add((Id)pId);
            }
        }
        
        List<Map<String, Object>> allCharts = getAllChartDatasets(fromDate, toDate,SelectedDateField,profileIds);
        
        Set<String> allLabels = new Set<String>();
        for (Map<String, Object> chart : allCharts) {
            allLabels.addAll((List<String>) chart.get('labels'));
        }
        
        List<String> sortedLabels = new List<String>(allLabels);
        sortedLabels.sort();
        
        List<KAM_Profile__c> profiles = fetchKamProfiles(allLabels);
        Map<String, String> idToName = new Map<String, String>();
        for (KAM_Profile__c profile : profiles) {
            idToName.put(profile.Id, profile.KAM__r.Name);
        }
        
        List<Map<String, Object>> datasets = new List<Map<String, Object>>();
        for (Map<String, Object> chart : allCharts) {
            List<String> labels = (List<String>) chart.get('labels');
            Map<String, Object> datasetMap = (Map<String, Object>) ((List<Object>) chart.get('datasets'))[0];
            List<Object> rawData = (List<Object>) datasetMap.get('data');
            
            Map<String, Integer> labelToCount = new Map<String, Integer>();
            for (Integer i = 0; i < labels.size(); i++) {
                labelToCount.put(labels[i], (Integer) rawData[i]);
            }
            
            List<Integer> normalizedData = new List<Integer>();
            for (String l : sortedLabels) {
                normalizedData.add(labelToCount.containsKey(l) ? labelToCount.get(l) : 0);
            }
            
            datasets.add(new Map<String, Object>{
                'label' => (String) datasetMap.get('label'),
                    'data' => normalizedData
                    });
        }
        
        List<String> readableLabels = new List<String>();
        for (String id : sortedLabels) {
            readableLabels.add(idToName.containsKey(id) ? idToName.get(id) : id);
        }
        
        
        // 🔍 Contact Count Line Dataset
        String contactQuery = 'SELECT KAM_Profile__c, COUNT(Id) FROM Contact WHERE';
        List<String> contactConditions = new List<String>();
        contactConditions.add(KAM_ProfileIds != null && !KAM_ProfileIds.isEmpty() ? 'KAM_Profile__c IN :KAM_ProfileIds' : 'KAM_Profile__c != null');
        
        
        if (fromDate != null && SelectedDateField != null) contactConditions.add(SelectedDateField+' >= :fromDate');
        if (toDate != null && SelectedDateField != null)  contactConditions.add(SelectedDateField+' <= :toDate');
        
        contactQuery += ' ' + String.join(contactConditions, ' AND ') + ' GROUP BY KAM_Profile__c';
        
        List<AggregateResult> contactResults = Database.query(contactQuery);
        Map<String, Integer> contactCountMap = new Map<String, Integer>();
        for (AggregateResult ar : contactResults) {
            contactCountMap.put((String) ar.get('KAM_Profile__c'), (Integer) ar.get('expr0'));
        }
        
        List<Integer> contactData = new List<Integer>();
        for (String profileId : sortedLabels) {
            contactData.add(contactCountMap.containsKey(profileId) ? contactCountMap.get(profileId) : 0);
        }
        
        datasets.add(new Map<String, Object>{
            'label' => 'Contact Count',
                'data' => contactData,
                'type' => 'line'
                });
        
        return new Map<String, Object>{
            'labels' => readableLabels,
                'datasets' => datasets
                };
                    }
    
    private static Map<String, Object> getChartData(String accountField, String datasetLabel, Date fromDate, Date toDate, Set<Id> KAM_ProfileIds,String SelectedDateField ) {
        List<String> labels = new List<String>();
        List<Integer> data = new List<Integer>();
        
        String query = 'SELECT KAM_Profile__c, COUNT(Id) FROM Contact WHERE';
        List<String> conditions = new List<String>();
        
        if (KAM_ProfileIds != null && !KAM_ProfileIds.isEmpty()) {
            conditions.add('KAM_Profile__c IN :KAM_ProfileIds');
        } else {
            conditions.add('KAM_Profile__c != null');
        }
        
        if (accountField != null) {
            conditions.add(accountField + ' != null');
        }
        
        if (fromDate != null && SelectedDateField != null) conditions.add(SelectedDateField+' >= :fromDate');
        if (toDate != null && SelectedDateField != null)  conditions.add(SelectedDateField+' <= :toDate');
        
        query += ' ' + String.join(conditions, ' AND ') + ' GROUP BY KAM_Profile__c';
        
        List<AggregateResult> results = Database.query(query);
        
        for (AggregateResult ar : results) {
            String kamProfile = (String) ar.get('KAM_Profile__c');
            Integer count = (Integer) ar.get('expr0');
            
            labels.add(kamProfile);
            data.add(count);
        }
        
        Map<String, Object> dataset = new Map<String, Object>();
        dataset.put('label', datasetLabel);
        dataset.put('data', data);
        
        Map<String, Object> chartData = new Map<String, Object>();
        chartData.put('labels', labels);
        chartData.put('datasets', new List<Map<String, Object>>{ dataset });
        
        return chartData;
    }
    
    private static List<Map<String, Object>> getAllChartDatasets(Date fromDate, Date toDate,String SelectedDateField, Set<Id> KAM_ProfileIds) {
        List<Map<String, Object>> datasets = new List<Map<String, Object>>();
        
        datasets.add(getChartData('Account.Are_you_playing_exclusively_with_us__c', 'Exclusive Flag', fromDate, toDate, KAM_ProfileIds, SelectedDateField));
        datasets.add(getChartData('Account.Loyalty_Provided_Filled_In__c', 'Loyalty Provide', fromDate, toDate, KAM_ProfileIds,SelectedDateField));
        datasets.add(getChartData('Account.Comments_on_Used_Competitors__c', 'Comments Of Competitors', fromDate, toDate, KAM_ProfileIds,SelectedDateField));
        datasets.add(getChartData('Account.Other_Competitor__c', 'Other Competitors', fromDate, toDate, KAM_ProfileIds,SelectedDateField));
        datasets.add(getChartData('Account.Other_Reasons_for_using_Competitors__c', 'Competitor Reason', fromDate, toDate, KAM_ProfileIds, SelectedDateField));
        datasets.add(getChartData('Account.Wallet_share_with_competitor_for_product__c', 'Wallet Share - Product', fromDate, toDate, KAM_ProfileIds, SelectedDateField));
        datasets.add(getChartData('Account.Wallet_share_with_competitor_for_service__c', 'Wallet Share - Service', fromDate, toDate, KAM_ProfileIds, SelectedDateField));
        datasets.add(getChartData('Account.Wallet_share_with_competitor__c', 'Wallet Share', fromDate, toDate, KAM_ProfileIds, SelectedDateField));
        datasets.add(getChartData('Account.VIP_Service_at_competitor__c', 'VIP Service', fromDate, toDate, KAM_ProfileIds, SelectedDateField));
        datasets.add(getChartData('Account.Reason_for_Competitors_Used__c', 'Reason for Competitor', fromDate, toDate, KAM_ProfileIds, SelectedDateField));
        
        return datasets;
    }
    
    public static List<KAM_Profile__c> fetchKamProfiles(Set<String> KAM_ProfileIds) {
        String baseQuery = 'SELECT Id, Name, KAM_Name__c, KAM__r.Name,API_KAM__c FROM KAM_Profile__c';
        String filters = ' WHERE RecordType.DeveloperName = \'KAM_Profile\' AND Active__c = true';
        String orderLimit = ' ORDER BY Name LIMIT 2000';
        
        if (KAM_ProfileIds != null && !KAM_ProfileIds.isEmpty()) {
            return Database.query(baseQuery + filters + ' AND Id IN :KAM_ProfileIds' + orderLimit);
        } else
            return Database.query(baseQuery + filters + orderLimit);
    }
}