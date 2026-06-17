/* 
About
------
Description: Test class to cover the scenarios implemented in class Techsson_UserAccount_BATCH_SCH.
Created Date: Apr 2024

History
-------
Created : Apr 2024 Jyothirmai M

*/
@isTest
public with sharing class Techsson_UserAccount_BATCH_SCH_TEST {
    
    public static testmethod void UserAccount_BATCH_SCH_TEST(){ 
        Test.startTest();
        Techsson_UserAccount_BATCH_SCH testsche = new Techsson_UserAccount_BATCH_SCH();
		String sch = '0 0 23 * * ?';
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('techsson_mock');
        mock.setStatusCode(200);
        mock.setHeader('Content-Type', 'application/json');
        
        // Set the mock callout mode
        Test.setMock(HttpCalloutMock.class, mock);
		system.schedule('Test Techsson_UserAccount_BATCH_SCH', sch, testsche );
        Test.stopTest();  
	}
}