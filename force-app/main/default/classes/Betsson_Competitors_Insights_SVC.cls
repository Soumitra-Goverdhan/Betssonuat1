public with sharing class Betsson_Competitors_Insights_SVC {
    /**
     * Runs the competitor insights aggregation query.
     * @param userAccount_RecordTypeId The RecordTypeId for filtering Contacts assigned to KAM.
     * @param fromDate The start date for filtering Contacts.
     * @param toDate   The end date for filtering Contacts.
     * @return List of AggregateResult containing country code, competitor flag, and counts.
     */
    @AuraEnabled(cacheable=true)
    public static List<AggregateResult> getCompetitorInsights(Date fromDate, Date toDate,String SelectedDateField) {
        String userAccount_RecordTypeId = UTIL_OrgSettings.getRecordTypeId_UserAccountsOnContact();

        // Default to last 6 months if null
        if (fromDate == null || toDate == null) {
            toDate = Date.today();
            fromDate = toDate.addMonths(-6);
        }

        // Query all countries where competitor reporting is enabled
        List<Country__c> enabledCountries = [
            SELECT Country_Code__c
            FROM Country__c
            WHERE Enable_Competitors_Report__c = true
        ];

        List<String> allowedCountries = new List<String>();
        for (Country__c c : enabledCountries) {
            allowedCountries.add(c.Country_Code__c);
        }

        if (allowedCountries.isEmpty()) {
            return new List<AggregateResult>();
        }

        // Query Contacts assigned to KAM and only in allowed countries
        List<AggregateResult> results;
        if (SelectedDateField == 'SystemModstamp') {
            results = [
                SELECT Country__r.Country_Code__c countryName, Account.Has_Competitor_Information__c hasCompetitor, COUNT(Id) cnt
                FROM Contact WHERE Country__r.Country_Code__c != null
                  AND Country__r.Country_Code__c IN :allowedCountries
                  AND SystemModstamp >= :fromDate AND SystemModstamp <= :toDate
                GROUP BY Country__r.Country_Code__c, Account.Has_Competitor_Information__c
            ];
        } else {
            results = [
                SELECT Country__r.Country_Code__c countryName, Account.Has_Competitor_Information__c hasCompetitor, COUNT(Id) cnt
                FROM Contact WHERE Country__r.Country_Code__c != null
                  AND Country__r.Country_Code__c IN :allowedCountries
                  AND CreatedDate >= :fromDate AND CreatedDate <= :toDate
                GROUP BY Country__r.Country_Code__c, Account.Has_Competitor_Information__c
            ];
        }

        return results;
    }
}