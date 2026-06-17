/* 
About
------
Description: After Update trigger on Contact.
Created Date: Oct 2022

History
-------
Created : Oct 2022 Jyothirmai M

*/
trigger Contact_AfterUpdate on Contact (after update) {
    if(!UTIL_OrgSettings.isTriggersDisabled()){
        String userAccount_RecordTypeId=UTIL_OrgSettings.getRecordTypeId_UserAccountsOnContact();
        List<Contact> introContacts = new List<Contact>();
        List<Contact> selfExclusionContacts = new List<Contact>();  
        Set<Id> contactIdsToRemoveInActiveCampaignMembers = new Set<Id>();      
        for (Contact con : Trigger.new){
            Contact oldcon = Trigger.oldMap.get(con.ID);
            if ((oldcon.OwnerId != con.OwnerId) && (con.RecordTypeId==userAccount_RecordTypeId) && con.User_Account_Status__c != null && con.User_Account_Status__c.equalsIgnoreCase('Active') && con.Receive_Introduction_Notification__c && con.Owner_Alias__c != null && !con.Owner_Alias__c.equalsIgnoreCase('CCRM') && (con.Monthly_Segment__c==System.Label.SEGMENT_VIP_KEYACCOUNT || con.Monthly_Segment__c==System.Label.SEGMENT_VIP_DIAMOND)){
                introContacts.add(con);        
            }
            if(oldcon.User_Account_Status__c != null && oldcon.User_Account_Status__c.equalsIgnoreCase('ExclusionRequestedByCustomer') && con.User_Account_Status__c != null && con.User_Account_Status__c.equalsIgnoreCase('Active') && con.Receive_Exit_Self_Exclusion_Notification__c){
                selfExclusionContacts.add(con);
            }
            if(con.RecordTypeId==userAccount_RecordTypeId && ((oldcon.User_Account_Status__c != con.User_Account_Status__c && con.User_Account_Status__c != null && con.User_Account_Status__c.equalsIgnoreCase('Active')) || (oldcon.Accept_Personal_Contact__c != con.Accept_Personal_Contact__c && con.Accept_Personal_Contact__c != null && con.Accept_Personal_Contact__c.equalsIgnoreCase('No')))){
                contactIdsToRemoveInActiveCampaignMembers.add(con.Id);    
            }
            
        }
        
        //Execute the logic in service class
        if(!introContacts.isEmpty())Betsson_Contact_SVC.createTasksOn_VIP_ContactOwnwerChange(introContacts);
        if(!selfExclusionContacts.isEmpty())Betsson_Contact_SVC.postUpdatedContactsChatterFeeds(selfExclusionContacts);
        if(!contactIdsToRemoveInActiveCampaignMembers.isEmpty())Betsson_Contact_SVC.removeCampaignMembers(contactIdsToRemoveInActiveCampaignMembers);
    }
}