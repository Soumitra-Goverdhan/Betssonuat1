/* 
About
------
Description: Org wide settings to be used by all code in the organization.
Created Date: Oct 2022

History
-------
Created : Oct 2022 Jyothirmai M

*/
public with sharing class UTIL_OrgSettings {
    Public static Central_CRM__c ccrm_settings=Central_CRM__c.getOrgDefaults(); 
    Public static Zecure_CRM__c zecure_settings=Zecure_CRM__c.getOrgDefaults();
    Public static BatchJob__c batch_settings=BatchJob__c.getOrgDefaults();
   // Public static Set<String> VIP_ASSIGNMENT_KEYS = getContactAssignmentKeys();


    Public static boolean isTriggersDisabled(){
        user u=getUserInformation(UserInfo.getUserId());
        return (u != null && u.Disable_All_Triggers__c != null) ? u.Disable_All_Triggers__c : false;
    }
    Public static boolean isContactAssignmentRulesDisabled(){
        user u=getUserInformation(UserInfo.getUserId());
        return (u != null && u.DIsable_Contact_Assignment_Rules__c != null) ? u.DIsable_Contact_Assignment_Rules__c : false;
    }
    Public static user getUserInformation(Id UserId){
        return (UserId != null) ? [Select Id,DIsable_Contact_Assignment_Rules__c,Disable_All_Triggers__c from User where Id=:UserId]: null;
    }
    Public static String getUserId_CCRM(){
        Central_CRM__c CCRM = Central_CRM__c.getOrgDefaults();
        return CCRM.UserID__c;
    }
    Public static String getKAM_ProfileId_CCRM(){
        Central_CRM__c CCRM = Central_CRM__c.getOrgDefaults();
        return CCRM.KAMProfileID__c;
    }
    /*public static Set<String> getSegmentValuesToAssignContacts(String source) {  
        Set<String> segmentValues = new Set<String>();
        for (VIP_Segment__mdt segment : VIP_Segment__mdt.getAll().values()) {
            if(source==null)segmentValues.add(segment.SegmentValue__c);
            if(segment.BrandGroup__c==source)segmentValues.add(segment.SegmentValue__c);
        }
        return segmentValues;
    }*/
    public static Set<String> getBrandGroups_PVIP_Conversion() {  
        Set<String> brandGroups = new Set<String>();
        for (Brand_Group__mdt bg : Brand_Group__mdt.getAll().values()) {
            if(bg.Enable_PVIP_Conversion__c)brandGroups.add(bg.DeveloperName);
        }
        return brandGroups;
    }
    public static Set<String> getBrandGroups_Batch_VIP_Assignment() {  
        Set<String> brandGroups = new Set<String>();
        for (Brand_Group__mdt bg : Brand_Group__mdt.getAll().values()) {
            if(bg.Enable_VIP_Batch_Assignments__c)brandGroups.add(bg.DeveloperName);
        }
        return brandGroups;
    }
    public static Set<String> getValidAssignmentDayBrandGroups() {  
        Set<String> brandGroups=getBrandGroups_Batch_VIP_Assignment();
        Map<String, Set<String>> assignmentDaysByBrandGroup = getAssignmentDaysByBrandGroup();
        Set<String> validBrandGroups = new set<String>();
        for (String bg : brandGroups) {
            if (Betsson_Contact_AssignmentUtility_SVC.isAssignmentDayForBrandGroup(bg, assignmentDaysByBrandGroup)) validBrandGroups.add(bg);
        }
        return validBrandGroups;
    }

    
    /*public static Set<String> getContactAssignmentKeys() {  
        Set<String> keys = new Set<String>();
        for (Contact_Assignment_Key__mdt key : Contact_Assignment_Key__mdt.getAll().values()) {
            Keys.add(key.Compound_Key__c);
        }
        return keys;
    }*/
    
    public static Map<String, Set<String>> getAssignmentDaysByBrandGroup() {
        Map<String, Set<String>> assignmentDaysMap = new Map<String, Set<String>>();
        for (Assignment_Day__mdt rule : Assignment_Day__mdt.getAll().values()) {
            if (!String.isBlank(rule.Day_In_Month__c)) {
                String brandGroup = rule.BrandGroup__c;
                String dayValue   = rule.Day_In_Month__c.trim();
                if (!assignmentDaysMap.containsKey(brandGroup))  assignmentDaysMap.put(brandGroup, new Set<String>());
                assignmentDaysMap.get(brandGroup).add(dayValue);
            }
        }
        return assignmentDaysMap;
    }
     public static Map<String, Set<String>> get_VIP_SegmentsByBrandGroup() {
        Map<String, Set<String>> VIP_SegmentsByBrandGroup = new Map<String, Set<String>>();
        for (VIP_Segment__mdt vs : VIP_Segment__mdt.getAll().values()) {
            if (!String.isBlank(vs.BrandGroup__c)) {
                if (!VIP_SegmentsByBrandGroup.containsKey(vs.BrandGroup__c))  VIP_SegmentsByBrandGroup.put(vs.BrandGroup__c, new Set<String>());
                VIP_SegmentsByBrandGroup.get(vs.BrandGroup__c).add(vs.SegmentValue__c);
            }
        }
        return VIP_SegmentsByBrandGroup;
    }
    Public static String getRecordTypeId_UserAccountsOnContact(){
        return Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Users_Accounts').getRecordTypeId();
    }
    Public static String getRecordTypeId_pvipOnContact(){
        return Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('PVIP').getRecordTypeId();
    }
    Public static String getRecordTypeId_PreUserAccountOnContact(){
        return Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Pre_User_Account').getRecordTypeId();
    }
    Public static String getRecordTypeId_StandardOnContact(){
        return Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Standard').getRecordTypeId();
    }
    
}