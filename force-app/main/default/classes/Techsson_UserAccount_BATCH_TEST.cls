/* 
About
------
Description: Test class to cover the scenarios implemented in class Techsson_UserAccount_BATCH.
Created Date: Apr 2024

History
-------
Created : Apr 2024 Jyothirmai M

*/
@isTest
public with sharing class Techsson_UserAccount_BATCH_TEST {
    public static testmethod void UserAccount_BATCH_TEST(){ 
        
        Test.startTest();
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('techsson_mock');
        mock.setStatusCode(200);
        mock.setHeader('Content-Type', 'application/json');
        
        // Set the mock callout mode
        Test.setMock(HttpCalloutMock.class, mock);
        Techsson_UserAccount_BATCH ub = new Techsson_UserAccount_BATCH(new Set<String>{'SE'});
		Database.executebatch(ub);
	
        Test.stopTest();  
	}
}