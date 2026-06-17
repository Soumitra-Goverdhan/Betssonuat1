/* 
About
------
Description: Service class that assigns the contacts to the right owners and KAMs
Created Date: Jan 2023

History
-------
Created : Jan 2023 Jyothirmai M

*/
public with sharing class Betsson_Contact_Assignment_SVC {
    @InvocableMethod
    public static void assignOwnerAndKAMs(List<ID> contactid) {   
    }
    Public Static Void assignUserAccountRecordType(List<Contact> assignRecordTypeOnConatct){
        Set<Id> brandIds=new Set<Id>();
        for(Contact c : assignRecordTypeOnConatct){
            brandIds.add(c.Brand_Name__c);
        }
        String userAccountRecordTypeId=UTIL_OrgSettings.getRecordTypeId_UserAccountsOnContact();
        Map<Id, String> brandGroupById = (!brandIds.isEmpty()) ?Betsson_Brand_SVC.getBrandGroupById() : new Map<Id, String>();
        String stdAccount_RecordTypeId=UTIL_OrgSettings.getRecordTypeId_StandardOnContact();
        for(Contact c :assignRecordTypeOnConatct){
            if((c.customerGuid__c != null)&& c.RecordTypeId==stdAccount_RecordTypeId){
                Boolean validSegment = Betsson_Contact_AssignmentUtility_SVC.isValidSegment(c,brandGroupById.get(c.Brand_Name__c));
                if(validSegment){
                    c.RecordTypeId=userAccountRecordTypeId;
                }
            }
        }
    }
    
   public static void processContactAssignments(List<Contact> contactsToBeAssigned,Map<Id, Contact> oldContactMap, String TRIGGER_CONTEXT) {
    Set<Id> brandIds = new Set<Id>();
    for (Contact c : contactsToBeAssigned) if (c.Brand_Name__c != null) brandIds.add(c.Brand_Name__c);

    Map<String, Set<String>> assignmentDaysByBrandGroup = UTIL_OrgSettings.getAssignmentDaysByBrandGroup();
    system.debug('assignmentDaysByBrandGroup**'+assignmentDaysByBrandGroup);
    Map<Id, String> brandGroupById = brandIds.isEmpty() ? new Map<Id, String>() : Betsson_Brand_SVC.getBrandGroupById();

    List<Contact> systemUserContacts = new List<Contact>(), kamIdentifier_VIP_Contacts = new List<Contact>();
    String userAccount_RecordTypeId = UTIL_OrgSettings.getRecordTypeId_UserAccountsOnContact(),
           pvip_RecordTypeId       = UTIL_OrgSettings.getRecordTypeId_pvipOnContact();

    for (Contact c : contactsToBeAssigned) {
        String brandGroup = brandGroupById.get(c.Brand_Name__c);
        Boolean isUserAccount = c.RecordTypeId == userAccount_RecordTypeId;
        Boolean validSegment  = isUserAccount ? Betsson_Contact_AssignmentUtility_SVC.isValidSegment(c, brandGroup) : true;
        System.Debug('Valid segment**'+validSegment);
        System.Debug('Brand group**'+brandGroup);

        if(validSegment && (c.KAM_Assignment_TimeStamp__c == null || (oldContactMap != null && oldContactMap.containsKey(c.Id) && c.Monthly_Segment__c !=oldContactMap.get(c.Id).Monthly_Segment__c ))){
            c.KAM_Assignment_TimeStamp__c=isUserAccount? system.now():c.CreatedDate;
        } 
       // if(!validSegment && c.KAM_Assignment_TimeStamp__c != null) c.KAM_Assignment_TimeStamp__c=null;
        if (!validSegment ) {
            if (c.KAM_Removal_TimeStamp__c == null) c.KAM_Removal_TimeStamp__c = System.now();
            c.KAM_Profile_Identifier__c = null;
            continue;
        } 

        if (validSegment && c.customerGuid__c != null && (isUserAccount || (c.RecordTypeId == pvip_RecordTypeId && c.Managed_PVIP__c))) {
            Contact oldCon = (oldContactMap != null) ? oldContactMap.get(c.Id) : null;
            Boolean hasToExecute = true;
            // Metadata-driven assignment day
            Boolean isAssignmentDay = Betsson_Contact_AssignmentUtility_SVC.isAssignmentDayForBrandGroup(brandGroup, assignmentDaysByBrandGroup);
            System.Debug('isAssignmentDay**'+isAssignmentDay);
            hasToExecute = (hasToExecute && isUserAccount && (brandGroup == 'REALM' || brandGroup == 'TECHSSON')) ? ((c.First_Deposit_Date__c != null && c.First_Deposit_Date__c.date().daysBetween(Date.today()) >= 30) || (oldCon != null && c.CreatedDate.date().daysBetween(Date.today()) >= 30)): hasToExecute;
            hasToExecute = (hasToExecute && oldCon != null && isUserAccount) ? isAssignmentDay : hasToExecute;
            hasToExecute = hasToExecute? (oldCon == null ? (c.KAM_Profile__c == null && c.Monthly_Segment__c != null && c.Brand_Name__c != null && c.Country__c != null): (c.KAM_Profile__c == null || c.Monthly_Segment__c != oldCon.Monthly_Segment__c || c.User_Account_Status__c != oldCon.User_Account_Status__c|| c.Product_Segment__c != oldCon.Product_Segment__c|| c.Brand_Name__c != oldCon.Brand_Name__c|| c.Country__c != oldCon.Country__c)): false;
            System.debug('Assignment check result for ' + c.Id + ' → ' + hasToExecute);
            if (hasToExecute) kamIdentifier_VIP_Contacts.add(c);
            
        }
    }

        if (!kamIdentifier_VIP_Contacts.isEmpty()) assignKeyAccountManagerOnCustomers(kamIdentifier_VIP_Contacts);
        //if (!systemUserContacts.isEmpty()) assignContactsToSystemUsers(systemUserContacts, !Trigger.isExecuting);
}
    public static void assignKeyAccountManagerOnCustomers(List<Contact> contactsToBeAssigned) {
        Map<String, Contact> contactByCustomerId = Betsson_Contact_AssignmentUtility_SVC.getContactsByCustomerId(contactsToBeAssigned);
        contactByCustomerId.putAll(Betsson_Contact_AssignmentUtility_SVC.getIdentifierAssignedCustomers(contactByCustomerId));
        
        
        if(!contactByCustomerId.isEmpty()){
            
            List<Contact> assignContacts=new List<Contact>();
            
            Map<String, Id> prefered_KAM_ID_BY_ContactId = new Map<String, Id>();
            for (Contact con : contactByCustomerId.values()){ 
                system.debug('con.KAM_Profile_Identifier__c********'+con.KAM_Profile_Identifier__c);  
                if(!String.isBlank(con.KAM_Profile_Identifier__c)){
                    assignContacts.add(con);
                    if (con.Preferred_KAM__c != null){
                        prefered_KAM_ID_BY_ContactId.Put(con.customerGuid__c,con.Preferred_KAM__c);
                    }else if (con.Previous_KAM__c != null){
                        prefered_KAM_ID_BY_ContactId.Put(con.customerGuid__c,con.Previous_KAM__c);
                    }  
                }        
            }                    
            if(!contactsToBeAssigned.isEmpty())Betsson_Contact_AssignmentRules_SVC.executeContactAssignmentRules(contactsToBeAssigned,prefered_KAM_ID_BY_ContactId);               
        }
    }
    public static void executeContactAssignmentRulesPreferences(List<Contact> contactsToBeAssigned){
        assignKeyAccountManagerOnCustomers(contactsToBeAssigned);
    }
    public static void assignContactsToSystemUsers(List<Contact> non_VIP_Contacts) {
        assignContactsToSystemUsers(non_VIP_Contacts, false);
    }
    public static void assignContactsToSystemUsers(List<Contact> non_VIP_Contacts, Boolean doUpdate) { 
        Map<ID, Brand__c> zecureBranbById=Betsson_Brand_SVC.getZecureBrands();
        Central_CRM__c ccrm_settings=Central_CRM__c.getOrgDefaults();
        Zecure_CRM__c zecure_settings=Zecure_CRM__c.getOrgDefaults();
        List<Contact> non_VIP_Contacts_To_Update=new List<Contact>();
        for(Contact con: non_VIP_Contacts){
            con.Hidden_Contact__c=true;
            con.Previous_KAM__c = con.OwnerId;
            if(con.KAM_Removal_TimeStamp__c == null) con.KAM_Removal_TimeStamp__c = System.now();
            con.KAM_Removed_At__c=system.now();
            con.Execute_Batch_Assignment__c = false;
            if(!zecureBranbById.containsKey(con.Brand_Name__c)){                        
                con.OwnerId = ccrm_settings.UserID__c;
                con.KAM_Profile__c = ccrm_settings.KAMProfileID__c;
            }else{
                con.OwnerId = zecure_settings.UserID__c;
                con.KAM_Profile__c = zecure_settings.KAMProfileID__c;
            }
            if(doUpdate)non_VIP_Contacts_To_Update.add(con);
        }
        if(!non_VIP_Contacts_To_Update.isEmpty())DataBase.update(non_VIP_Contacts_To_Update,false);
    }
    public static void assignContactsToProfiles(List<contact> contacts,String userFieldName){
        Map<ID, KAM_Profile__c> profileByOwnerId = new Map<ID, KAM_Profile__c>();
        for(KAM_Profile__c kamp: [SELECT Id,Name,KAM__c,Manage_Product_Segments__c,Manage_VIP_Customers__c,Manage_VIP_Key_Account_Customers__c,Manage_VIP_DIAMONDs_Customers__c FROM KAM_Profile__c WHERE Active__c = true ]){
            profileByOwnerId.put(kamp.KAM__c,kamp);
            profileByOwnerId.put(kamp.Id,kamp);
        }
        userFieldName=(userFieldName != null)?userFieldName:'OwnerId';
        
        for (Contact c : contacts) {
            if(userFieldName == 'Preferred_KAM__c'){
                c.OwnerId = (Id)c.get(userFieldName);
                if(profileByOwnerId.containsKey(c.OwnerId))c.KAM_Profile__c =  profileByOwnerId.get(c.OwnerId).Id;
            }
            
            if(userFieldName == 'OwnerId'){
                if(profileByOwnerId.containsKey(c.OwnerId))c.KAM_Profile__c =  profileByOwnerId.get(c.OwnerId).Id;
            }
        }
    } 
    Public class FLOW_Variables_SVC {
        @InvocableVariable(required=true)
        Public DateTime fromDateTime; 
        @InvocableVariable(required=true)
        Public DateTime toDateTime; 
        @InvocableVariable
        Public String filterDateFieldName;
        @InvocableVariable
        Public String countryIds;
        @InvocableVariable
        Public String brandIds;
        @InvocableVariable
        Public Boolean excludeHiddenContacts;
    }
    
    
}