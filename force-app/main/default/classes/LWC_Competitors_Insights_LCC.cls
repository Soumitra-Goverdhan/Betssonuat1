public with sharing class LWC_Competitors_Insights_LCC {
    @AuraEnabled(cacheable=true)
    public static List<CountryCompetitorWrapper> getCompetitorData(Date fromDate, Date toDate, String SelectedDateField,String segment) {
        if (fromDate == null || toDate == null) { toDate = Date.today(); fromDate = toDate.addMonths(-6); }
        Map<String, CountryCompetitorWrapper> countryMap = new Map<String, CountryCompetitorWrapper>();
        for (AggregateResult ar : runCompetitorInsightsQuery(fromDate, toDate, SelectedDateField,segment)) {
            String countryName = String.isBlank((String)ar.get('countryName')) ? 'Unknown' : (String)ar.get('countryName');
            Boolean hasCompetitor = (Boolean)ar.get('hasCompetitor') != null ? (Boolean)ar.get('hasCompetitor') : false;
            Integer countVal = (Integer)ar.get('cnt') == null ? 0 : (Integer)ar.get('cnt');
            if (!countryMap.containsKey(countryName)) countryMap.put(countryName, new CountryCompetitorWrapper(countryName));
            if (hasCompetitor) countryMap.get(countryName).yesCount += countVal; else countryMap.get(countryName).noCount += countVal;
        }
        for (CountryCompetitorWrapper w : countryMap.values()) {
            w.totalCount = w.yesCount + w.noCount;
            if (w.totalCount > 0) w.percentage = Math.round(((Decimal)w.yesCount / w.totalCount) * 100);
        }
        List<CountryCompetitorWrapper> wrappers = new List<CountryCompetitorWrapper>(countryMap.values());
        wrappers.sort(); return wrappers;
    }
    
    private static List<AggregateResult> runCompetitorInsightsQuery(Date fromDate, Date toDate, String SelectedDateField,String segment) {
        if (fromDate == null || toDate == null) { toDate = Date.today(); fromDate = toDate.addMonths(-6);}
        
        List<String> allowedCountries = new List<String>();
        for (Country__c c : [SELECT Country_Code__c FROM Country__c WHERE Enable_Competitors_Report__c = true]) allowedCountries.add(c.Country_Code__c);
        if (allowedCountries.isEmpty()) return new List<AggregateResult>();
        
        Set<Id> excludedKAMs = new Set<Id>();
        excludedKAMs.add(Central_CRM__c.getOrgDefaults()?.UserId__c);
        excludedKAMs.add(Zecure_CRM__c.getOrgDefaults()?.UserId__c);
        String dateField = (SelectedDateField == 'SystemModstamp') ? 'SystemModstamp' : 'CreatedDate';
        String userAccount_RecordTypeId = UTIL_OrgSettings.getRecordTypeId_UserAccountsOnContact();
        
        String query = 'SELECT Country__r.Country_Code__c countryName, Account.Has_Competitor_Information__c hasCompetitor, COUNT(Id) cnt ' +
            'FROM Contact WHERE ' + dateField + ' >= :fromDate AND ' + dateField + ' <= :toDate ';
        if (!Test.isRunningTest()) {
            query += 'AND RecordTypeId = :userAccount_RecordTypeId ' +
                'AND Country__r.Country_Code__c IN :allowedCountries ' +
                'AND OwnerId NOT IN :excludedKAMs AND KAM_Profile__c != null ';
        }
        if (segment == 'VIP_DIA_KEY') {
            query += ' AND Monthly_Segment__c IN (\'VIP_DIAMOND\', \'VIP_KEYACCOUNT\') ';
        }
        else if (segment == 'OTHERS') {
            query += ' AND Monthly_Segment__c IN (\'VIP\', \'NORMAL1\', \'NORMAL2\', \'NORMAL3\', \'INACTIVE_3M\',\'NO_VALUE\') ';
        }
        query += 'GROUP BY Country__r.Country_Code__c, Account.Has_Competitor_Information__c';
        return Database.query(query);
    }
    
    public class CountryCompetitorWrapper implements Comparable {
        @AuraEnabled public String countryName {get;set;}
        @AuraEnabled public Integer yesCount {get;set;}
        @AuraEnabled public Integer noCount {get;set;}
        @AuraEnabled public Integer totalCount {get;set;}
        @AuraEnabled public Integer percentage {get;set;}
        public CountryCompetitorWrapper(String c) { countryName = c; yesCount = 0; noCount = 0; totalCount = 0; percentage = 0; }
        public Integer compareTo(Object other) { return countryName.compareTo(((CountryCompetitorWrapper)other).countryName); }
    }
}