/* 
About
------
Description: Test class to cover the scenarios implemented in class Techsson_GetUserAccount_BATCH_SCH.
Created Date: Jan 2024

History
-------
Created : Jan 2024 Jyothirmai M

*/
@isTest
public with sharing class Techsson_GetUserAccount_BATCH_TEST {
    public static testmethod void GetUserAccount_BATCH_TEST(){ 
        List<Brand__c> brands=new List<Brand__c>();
        brands.add(new Brand__c(Name ='NordicBetTest', Brand_ID_Platform__c = '23', Acronym__c = 'NBT'));
        brands.add(new Brand__c(Name ='BetsafeTest', Brand_ID_Platform__c = '23', Acronym__c = 'NBT'));  
        insert brands;
        
        Account a=new Account(Name = 'Test',Email__c='test@test.com', RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
        insert a;
        contact c2=Betsson_TEST_Utilities.getContact('Madeleine2', 'Test Markne', brands[0], true, 'test@test.com', Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),a);
        c2.customerGuid__c='XXXXYYYYZZZZ';
        insert c2;
        Test.startTest();
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('techsson_mock');
        mock.setStatusCode(200);
        mock.setHeader('Content-Type', 'application/json');
        
        // Set the mock callout mode
        Test.setMock(HttpCalloutMock.class, mock);
        Techsson_GetUserAccount_BATCH ub = new Techsson_GetUserAccount_BATCH();
		Database.executebatch(ub);
	
        Test.stopTest();  
	}
}