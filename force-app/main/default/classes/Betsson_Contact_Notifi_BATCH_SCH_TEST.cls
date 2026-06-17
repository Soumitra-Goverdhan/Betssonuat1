/* 
About
------
Description: test class that covers the scenarios in Betsson_Contact_Notification_BATCH_SCH
Created Date: Jun 2023

History
-------
Created : Jun 2023 Jyothirmai M

*/
@isTest
public with sharing class Betsson_Contact_Notifi_BATCH_SCH_TEST {
    public static testmethod void TesRunContact_Notifi_BATCH_SCH(){ 
        // Seconds Minutes Hours Day_of_month Month Day_of_week optional_year
        String CRON_EXP = '0 6 * * * ?';
        Test.startTest();
        User u1 = Betsson_TEST_Utilities.getUser('TA', 'Tasha','Attard','Tasha.Attard@betssongroup.com','MyCustomRole2',true,true,'Tasha.Attard.testcla11ss@betssongroup.com');
        insert u1;
        
        System.runAs(u1){ 
            String jobId = System.schedule('Update Betsson_Contact_Notification_BATCH_SCH', CRON_EXP, new Betsson_Contact_Notification_BATCH_SCH());
            CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
            System.assertEquals(CRON_EXP, ct.CronExpression);
            System.assertEquals(0, ct.TimesTriggered);
        }
        Test.stopTest();  
	}
}