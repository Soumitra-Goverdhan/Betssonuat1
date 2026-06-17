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
public with sharing class Techsson_GetUserAccount_BATCH_SCH_TEST {
    public static testmethod void GetUserAccount_BATCH_SCH_TEST(){ 
        Test.startTest();
        Techsson_GetUserAccount_BATCH_SCH testsche = new Techsson_GetUserAccount_BATCH_SCH();
		String sch = '0 0 23 * * ?';
		system.schedule('Test Techsson_GetUserAccount_BATCH_SCH', sch, testsche );
        Test.stopTest();  
	}
}