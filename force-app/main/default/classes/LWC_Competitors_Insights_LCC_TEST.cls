@isTest
private class LWC_Competitors_Insights_LCC_TEST {

    @isTest
    public static void test_VIP_ContactBatchAssignment() {

        User u1 = Betsson_TEST_Utilities.createUser('u1','u1','u1','u1@betssongroup.com','MyCustomRole1','u1.testclass@betssongroup.com');

        System.runAs(u1) {

            Country__c country = Betsson_TEST_Utilities.createCountry('Peru','PE'); country.Enable_Competitors_Report__c = true; update country;

            Brand__c brand = Betsson_TEST_Utilities.createBrand('Betsson','TECHSSON');

            String kamRecordTypeId = Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId();
            KAM_Profile__c kam = Betsson_TEST_Utilities.createKAMProfile(u1, kamRecordTypeId, false, true, true, true);
            KAM_Profile__c refreshedKAM = [SELECT Id, Name, KAM__c FROM KAM_Profile__c WHERE Id = :kam.Id];

            List<String> segments = new List<String>{ 'VIP_KEYACCOUNT', 'VIP_DIAMOND' };
            for (String seg : segments) Betsson_TEST_Utilities.createMonthlySegmentAssignmentRule(refreshedKAM, country, brand, seg);

            String userAccount_RecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId();

            Account a = Betsson_TEST_Utilities.createAccount('Test', Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
            a.Comments_on_Used_Competitors__c = 'xyz'; update a;

            Contact c1 = Betsson_TEST_Utilities.createContact('Test1', userAccount_RecordTypeId, country, brand, 'VIP_DIAMOND', 'VIP_DIAMOND', a);
            Contact c2 = Betsson_TEST_Utilities.createContact('Test2', userAccount_RecordTypeId, country, brand, 'NORMAL1', 'NORMAL1', a);

            Test.startTest();
            LWC_Competitors_Insights_LCC.getCompetitorData(null, null, 'CreatedDate', 'VIP_DIA_KEY');
            LWC_Competitors_Insights_LCC.getCompetitorData(null, null, 'SystemModstamp', 'OTHERS');
            LWC_Competitors_Insights_LCC.getCompetitorData(null, null, 'CreatedDate', 'ALL');
            Test.stopTest();
        }
    }

    @isTest
    static void testCountryCompetitorWrapperClass() {
        LWC_Competitors_Insights_LCC.CountryCompetitorWrapper w = new LWC_Competitors_Insights_LCC.CountryCompetitorWrapper('IN');
        w.yesCount = 3; w.noCount = 2; w.totalCount = 5; w.percentage = Math.round(((Decimal)w.yesCount / w.totalCount) * 100);
    }
}