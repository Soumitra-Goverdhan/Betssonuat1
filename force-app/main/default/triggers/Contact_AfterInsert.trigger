/* 
About
------
Description: After Insert trigger on Contact.
Created Date: Oct 2022

History
-------
Created : Oct 2022 Jyothirmai M

*/
trigger Contact_AfterInsert on Contact (after insert) {
    //condition to enebale or disabling this this trigger.
    List<Contact> introContacts = new List<Contact>();
    String userAccount_RecordTypeId=UTIL_OrgSettings.getRecordTypeId_UserAccountsOnContact();
    if(!UTIL_OrgSettings.isTriggersDisabled()){
        Set<Id> contactIds=new Set<Id>();
        Set<string> contactEmails=new Set<string>();
        for (Contact c :Trigger.new){ 
            if(c.Email != null){
                contactIds.add(c.Id);
                contactEmails.add(c.Email);
            }
            if ((c.RecordTypeId==userAccount_RecordTypeId) && c.User_Account_Status__c != null && c.User_Account_Status__c.equalsIgnoreCase('Active') && c.Receive_Introduction_Notification__c && c.Owner_Alias__c != null && !c.Owner_Alias__c.equalsIgnoreCase('CCRM') && !c.Owner_Alias__c.equalsIgnoreCase('zsyst') && (c.Monthly_Segment__c==System.Label.SEGMENT_VIP_KEYACCOUNT || c.Monthly_Segment__c==System.Label.SEGMENT_VIP_DIAMOND)){
                introContacts.add(c);        
            }
        }
        
        //Execute the logic in service class
        if((!contactEmails.isEmpty()) && (!contactIds.isEmpty()))Betsson_Contact_SVC.postCreatedContactsChatterFeeds(Trigger.new,contactIds,contactEmails);  
        if(!introContacts.isEmpty())Betsson_Contact_SVC.createTasksOn_VIP_ContactOwnwerChange(introContacts);
    }   
}