/* 
About
------
Description: Before Update trigger on Contact.
Created Date: Jun 2023

History
-------
Created : Jun 2023 Jyothirmai M

*/
trigger Contact_BeforeUpdate on Contact (before update) {
    
    List<Contact> dateContacts=new List<Contact>();  
    List<Contact> contactsToBeAssigned=new List<Contact>(); 
    List<Contact> non_VIP_Contacts=new List<Contact>();  
    List<Contact> assignKAM_OnOwnerChange=new List<Contact>(); 
    List<Contact> assignPreferredKAM=new List<Contact>(); 
    List<Contact> defaultContacts=new List<Contact>();
    Map<String, Set<String>> vipSegmentsByBrandGroup = UTIL_OrgSettings.get_VIP_SegmentsByBrandGroup();  
    String userAccount_RecordTypeId=UTIL_OrgSettings.getRecordTypeId_UserAccountsOnContact(); 
    String preUserAccount_RecordTypeId=UTIL_OrgSettings.getRecordTypeId_PreUserAccountOnContact(); 
    String stdAccount_RecordTypeId=UTIL_OrgSettings.getRecordTypeId_StandardOnContact(); 
    String pvip_RecordTypeId=UTIL_OrgSettings.getRecordTypeId_pvipOnContact(); 
    Boolean isContactAssignmentRulesDisabled=UTIL_OrgSettings.isContactAssignmentRulesDisabled();   
    Boolean isTriggersDisabled=UTIL_OrgSettings.isTriggersDisabled();
    Central_CRM__c ccrm_settings=Central_CRM__c.getOrgDefaults();
    Boolean isCCRM_User=(ccrm_settings.UserID__c== ((Id)UserInfo.getUserId()).to15());  
    Zecure_CRM__c zecure_settings=Zecure_CRM__c.getOrgDefaults();
     Boolean isZecure_User=(zecure_settings.UserID__c== ((Id)UserInfo.getUserId()).to15());  
    Set<string> contactEmails=new Set<string>();
    if(isCCRM_User && isZecure_User )Betsson_Contact_Assignment_SVC.assignUserAccountRecordType(Trigger.new);
    for (Contact c :Trigger.new){ 
        Contact oldContact=Trigger.oldMap.get(c.Id);
        if(isCCRM_User && c.RecordTypeId==preUserAccount_RecordTypeId && (!c.LastName.equalsIgnoreCase(oldContact.LastName)) && (!c.customerGuid__c.equalsIgnoreCase(c.LastName))){
            c.RecordTypeId=userAccount_RecordTypeId;
        }
        if(c.RecordTypeId==userAccount_RecordTypeId && oldContact.RecordTypeId==pvip_RecordTypeId){
            c.PVIP_Converted_To_UserAccount_At__c=System.now();
        }
        if(c.RecordTypeId==pvip_RecordTypeId && c.PVIP_To_UserAccount_TimeStamp__c ==null && c.Brand_Group__c!=null && c.Monthly_Segment__c!=null && vipSegmentsByBrandGroup.ContainsKey(c.Brand_Group__c)&& vipSegmentsByBrandGroup.get(c.Brand_Group__c).Contains(c.Monthly_Segment__c)){
            c.PVIP_To_UserAccount_TimeStamp__c=System.now();
        }
        
           
        if(!isContactAssignmentRulesDisabled ){
            if(!Betsson_Contact_AssignmentUtility_SVC.isExcludedFromAssignmentRules(c)){
                contactsToBeAssigned.add(c);
            }
        }
        if(!isTriggersDisabled){                   
            //new addtn
            if(c.OwnerId != oldContact.OwnerId && c.OwnerId != null && c.customerGuid__c != null){
                assignKAM_OnOwnerChange.add(c);
            }
            if(c.Preferred_KAM__c != oldContact.Preferred_KAM__c && c.Preferred_KAM__c != null && c.customerGuid__c != null){
                assignPreferredKAM.add(c);
            }
            
            if(c.DOB_Number__c != oldContact.DOB_Number__c )dateContacts.add(c);
            if(c.PVIP_Steps_Completed__c == false && c.KYCd__c && c.Rewards__c && c.Account_status_Limited_action__c && c.KAM_contact__c){
                c.PVIP_Steps_Completed_Date__c = System.now();  
                c.PVIP_Steps_Completed__c = true;
            } 
            
        }
    }                       
    //Execute the logic in service class
    Betsson_Contact_SVC.processContacts(Trigger.new, Trigger.oldMap);
    if(!dateContacts.isEmpty()) Betsson_Contact_SVC.setDateFieldsOnContact(dateContacts);
    
    /* Do not change the below methods order of execution */ 
    if(!contactsToBeAssigned.isEmpty()) Betsson_Contact_Assignment_SVC.processContactAssignments(contactsToBeAssigned,Trigger.oldMap,'BEFORE_UPDATE');
    if(!assignPreferredKAM.isEmpty()) Betsson_Contact_Assignment_SVC.assignContactsToProfiles(assignPreferredKAM,'Preferred_KAM__c'); 
    if(!assignKAM_OnOwnerChange.isEmpty()) Betsson_Contact_Assignment_SVC.assignContactsToProfiles(assignKAM_OnOwnerChange,'OwnerId'); 
}