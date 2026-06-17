/* 
About
------
Description: Before Insert trigger on Contact.
Created Date: Jun 2023

History
-------
Created : Jun 2023 Jyothirmai M

*/
trigger Contact_BeforeInsert on Contact (before insert) {
    String userAccount_RecordTypeId=Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(); 
    String stdAccount_RecordTypeId=Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Standard').getRecordTypeId();
    String pvip_RecordTypeId=Schema.SObjectType.Contact.getRecordTypeInfosByName().get('PVIP').getRecordTypeId();
    Boolean isContactAssignmentRulesDisabled=UTIL_OrgSettings.isContactAssignmentRulesDisabled();    
    Boolean isTriggersDisabled=UTIL_OrgSettings.isTriggersDisabled();
    Map<String, Set<String>> vipSegmentsByBrandGroup = UTIL_OrgSettings.get_VIP_SegmentsByBrandGroup();  
    List<Contact> contactsToBeAssigned=new List<Contact>(); 
    List<Contact> dateContacts=new List<Contact>(); 
    List<Contact> non_VIP_Contacts=new List<Contact>();
    Central_CRM__c ccrm_settings=Central_CRM__c.getOrgDefaults(); 
    Boolean isCCRM_User=(ccrm_settings.UserID__c== ((Id)UserInfo.getUserId()).to15()); 
    Zecure_CRM__c zecure_settings=Zecure_CRM__c.getOrgDefaults();
    Boolean isZecure_User=(zecure_settings.UserID__c== ((Id)UserInfo.getUserId()).to15()); 
    if(isCCRM_User && isZecure_User )Betsson_Contact_Assignment_SVC.assignUserAccountRecordType(Trigger.new);
    for (Contact c :Trigger.new){  
        if(!isTriggersDisabled){
            if(c.RecordTypeId==userAccount_RecordTypeId || (c.RecordTypeId==pvip_RecordTypeId)){
                if(c.DOB_Number__c != null )dateContacts.add(c);
            }
            if(c.RecordTypeId==pvip_RecordTypeId && c.PVIP_To_UserAccount_TimeStamp__c ==null && c.Brand_Group__c!=null && c.Monthly_Segment__c!=null && vipSegmentsByBrandGroup.ContainsKey(c.Brand_Group__c)&& vipSegmentsByBrandGroup.get(c.Brand_Group__c).Contains(c.Monthly_Segment__c)){
                c.PVIP_To_UserAccount_TimeStamp__c=System.now();
            }
        }
        if(!isContactAssignmentRulesDisabled ){
            if(!Betsson_Contact_AssignmentUtility_SVC.isExcludedFromAssignmentRules(c)){
                contactsToBeAssigned.add(c);
            }
        }
    }  

    
    //Execute the logic in service class
    Betsson_Contact_SVC.processContacts(Trigger.new,new Map<Id,Contact>());
    if(!dateContacts.isEmpty()) Betsson_Contact_SVC.setDateFieldsOnContact(dateContacts);
    if(!contactsToBeAssigned.isEmpty()) Betsson_Contact_Assignment_SVC.processContactAssignments(contactsToBeAssigned,null,'BEFORE_INSERT');
}