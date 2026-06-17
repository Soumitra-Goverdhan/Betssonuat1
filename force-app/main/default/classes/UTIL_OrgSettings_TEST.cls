/* 
About
------
Description: Test class to cover code coverage for UTIL_OrgSettings.
Created Date: Oct 2022

History
-------
Created : Oct 2022 Jyothirmai M

*/
@isTest
public with sharing class UTIL_OrgSettings_TEST {
    Public static testmethod void test_IsTriggersDisabled(){
        Id orgId=UserInfo.getOrganizationId();
        String uName_email=String.valueOf(orgId)+'TEST_USER'+DateTime.now().millisecond()+'@test.com';
        User u= new User(UserName=uName_email,email=uName_email,localeSidkey='en_US',LanguageLocaleKey='en_US',profileId=UserInfo.getProfileId(),LastName='LastName',TimeZonesidKey='GMT',EmailEncodingKey='UTF-8',alias='tcurunas');
        u.Disable_All_Triggers__c=true;
        System.runAs(u){
            Boolean isTriggerDisabled=UTIL_OrgSettings.isTriggersDisabled();
            Boolean isAssignmentDisabled=UTIL_OrgSettings.isContactAssignmentRulesDisabled();
            User u1 = UTIL_OrgSettings.getUserInformation(u.Id);
            String cCrmId =UTIL_OrgSettings.getUserId_CCRM();
            String kAM_ProfileId_CCRM=UTIL_OrgSettings.getKAM_ProfileId_CCRM();
            String rtId_UserAccountsOnContact=UTIL_OrgSettings.getRecordTypeId_UserAccountsOnContact();
            String rtId_pvipOnContact=UTIL_OrgSettings.getRecordTypeId_pvipOnContact();
            String rtId_StandardOnContact=UTIL_OrgSettings.getRecordTypeId_StandardOnContact();
            String rtId_preuser=UTIL_OrgSettings.getRecordTypeId_PreUserAccountOnContact();           
            system.assertEquals(true, isTriggerDisabled);
        }
        
    }
}