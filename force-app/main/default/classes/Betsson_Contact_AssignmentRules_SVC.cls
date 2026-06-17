/* 
About
------
Description: Service class that assigns the contacts to the right owners and KAMs
Created Date: Oct 2025

History
-------
Created : Oct 2025 Jyothirmai M

*/
public with sharing class Betsson_Contact_AssignmentRules_SVC {     
    public Static String userAccount_RecordTypeId=UTIL_OrgSettings.getRecordTypeId_UserAccountsOnContact(); 
    public Static String pvip_RecordTypeId=UTIL_OrgSettings.getRecordTypeId_pvipOnContact(); 
    public static void executeContactAssignmentRules(List<Contact> contactsToBeAssigned,Map<String, Id> prefered_KAM_ID_BY_CustomerId) {
        BatchJob__c batch_settings=BatchJob__c.getOrgDefaults();
        List<Contact> contactsToUpdate = new List<Contact>();
        List<Contact> defaultKAMContacts = new List<Contact>();
        
        Map<String, AssignmentRule__c> assignmentRuleByCustomerId =getContactAssignmentRuleByCustomerId(contactsToBeAssigned,prefered_KAM_ID_BY_CustomerId);
        
        for(Contact con: contactsToBeAssigned){
            if(con.customerGuid__c != null && assignmentRuleByCustomerId.containsKey(con.customerGuid__c)){
                AssignmentRule__c rule = assignmentRuleByCustomerId.get(con.customerGuid__c);
                if(rule!=null){
                    con = getAssignedContact(con, rule);
                    if ((!Trigger.isExecuting)) contactsToUpdate.add(con);
                }else{
                    Date non_VIP_GracePeriod=Date.today().addMonths(-((!Test.isRunningTest()) ? Integer.valueOf(batch_settings.Grace_Period_To_Re_Assign_Non_VIPs__c):1));
                    if(con.KAM_Removal_TimeStamp__c  < non_VIP_GracePeriod)defaultKAMContacts.add(con);
                }               
            }
        }     
        
        if ((!Trigger.isExecuting) && !contactsToUpdate.isEmpty()) Database.update(contactsToUpdate, false);
        // Final updates
        if ((!Trigger.isExecuting) && !defaultKAMContacts.isEmpty()) Betsson_Contact_Assignment_SVC.assignContactsToSystemUsers(defaultKAMContacts, (!Trigger.isExecuting));
    }
    private static Map<String, AssignmentRule__c> getContactAssignmentRuleByCustomerId(List<Contact> contactsToBeAssigned,Map<String, Id> prefered_KAM_ID_BY_CustomerId) {
        Map<String, Contact> contactByCustomerId = Betsson_Contact_AssignmentUtility_SVC.getContactsByCustomerId(contactsToBeAssigned);
        Central_CRM__c ccrm_settings = Central_CRM__c.getOrgDefaults();
        Zecure_CRM__c zecure_settings = Zecure_CRM__c.getOrgDefaults();
        Boolean isCCRM_User = (ccrm_settings.UserID__c == ((Id)UserInfo.getUserId()).to15());
        Map<String, List<AssignmentRule__c>> assignmentRulesByProfileIdentifier = getAssignmentRulesByProfileIdentifier(contactByCustomerId);
        Map<String, AssignmentRule__c> assignRuleByCustomerId = new Map<String, AssignmentRule__c>();
        Map<String, Contact> multiContenderContactByCustomerId=new Map<String, Contact>();
        Set<Id> multiContender_kamIds=new Set<Id>();
        for (Contact con : contactByCustomerId.values()) {
            List<AssignmentRule__c> rules = assignmentRulesByProfileIdentifier.get(con.KAM_Profile_Identifier__c);
            if (rules == null || rules.isEmpty()) {
                if (isCCRM_User && Trigger.isExecuting && Trigger.isInsert) con.addError(System.Label.User_Accounts_with_out_KAM_not_allowed);
                
            }else if(rules.Size()==1){
                assignRuleByCustomerId.put(con.CustomerGuid__c, rules[0]);
            }else if(rules.Size()>1){
                AssignmentRule__c rule = resolvePreferredKeyAccountManager(con, prefered_KAM_ID_BY_CustomerId, rules, isCCRM_User);
                if (rule != null){
                    assignRuleByCustomerId.put(con.CustomerGuid__c, rule);
                }else {
                    for(AssignmentRule__c rul: rules){  
                        multiContender_kamIds.add(rul.KAM_Profile__c);
                        multiContender_kamIds.add(rul.KAM_Profile__r.KAM__c);
                    }
                    multiContenderContactByCustomerId.put(con.CustomerGuid__c,con);
                }    
            }    
        }
        if (!multiContenderContactByCustomerId.isEmpty()) {
            Map<String, AssignmentRule__c> emailAssignmentRuleByCustomerId=getEmailMatchAssignmentRuleByCustomerId(multiContenderContactByCustomerId, assignmentRulesByProfileIdentifier);
            assignRuleByCustomerId.putAll(emailAssignmentRuleByCustomerId);
            for (Contact con : multiContenderContactByCustomerId.values()) {
                if(assignRuleByCustomerId.containsKey(con.CustomerGuid__c)) multiContenderContactByCustomerId.remove(con.CustomerGuid__c);
            }
            if (!multiContenderContactByCustomerId.isEmpty()) {
                Map<String, AssignmentRule__c> kam_assignRuleByCustomerId = getMultiContenderAssignmentRuleByCustomerId(multiContenderContactByCustomerId, assignmentRulesByProfileIdentifier, multiContender_kamIds);
                for (Contact c : multiContenderContactByCustomerId.values()){
                    if (kam_assignRuleByCustomerId.containsKey(c.CustomerGuid__c)) assignRuleByCustomerId.put(c.CustomerGuid__c, kam_assignRuleByCustomerId.get(c.CustomerGuid__c));
                } 
            }
            
        }     
        return assignRuleByCustomerId;
    }
    
    private static Map<String, List<AssignmentRule__c>> getAssignmentRulesByProfileIdentifier(Map<String, Contact> vipContactByCustomerId){
        Set<String> identifiers = new Set<String>();    
        for (Contact con : vipContactByCustomerId.values()) {
            if(!String.isBlank(con.KAM_Profile_Identifier__c))identifiers.add(con.KAM_Profile_Identifier__c);    
            
        }system.debug('identifiers******: '+identifiers);
        Map<String, List<AssignmentRule__c>> rulesByCustomerId = new Map<String, List<AssignmentRule__c>>();
        if(!identifiers.isEmpty()){
            List<AssignmentRule__c> rules = [SELECT KAM_Profile_Identifier__c,CompoundKey__c,RuleType__c, Country__c, Brand__c, KAM_Profile__r.Name,KAM_Profile__r.KAM__c, SegmentType__c, SegmentValue__c, Status__c, KAM_Profile__c FROM AssignmentRule__c WHERE KAM_Profile_Identifier__c IN :identifiers];      
            for (AssignmentRule__c rule : rules){
                if(!rulesByCustomerId.containsKey(rule.KAM_Profile_Identifier__c)){
                    rulesByCustomerId.put(rule.KAM_Profile_Identifier__c,new List<AssignmentRule__c>{rule});
                }else{
                    rulesByCustomerId.get(rule.KAM_Profile_Identifier__c).add(rule);
                }
            } 
            system.debug('rulesByCustomerId******: '+rulesByCustomerId);
        }
        return rulesByCustomerId;
    }
    private static Map<String, AssignmentRule__c> getEmailMatchAssignmentRuleByCustomerId( Map<String, Contact> multiContenderContacts,Map<String, List<AssignmentRule__c>> assignmentRulesByProfileIdentifier) {
        Set<String> nonVipOwnerIds = new Set<String>{ UTIL_OrgSettings.ccrm_settings.UserID__c, UTIL_OrgSettings.zecure_settings.UserID__c };
            Map<String, String> emailAddressByCustomerId = new Map<String, String>();
        for (Contact c : multiContenderContacts.values()){
            if (c.Email != null) emailAddressByCustomerId.put(c.CustomerGuid__c, c.Email);
        }
        set<String> contactRecordTypes=new Set<String>{pvip_RecordTypeId,userAccount_RecordTypeId};
            List<Contact> emailMatchedContacts = [SELECT Id, Name, Email, CustomerGuid__c, OwnerId, KAM_Profile__c FROM Contact WHERE Email IN :emailAddressByCustomerId.values() AND RecordTypeId IN:contactRecordTypes AND CustomerGuid__c NOT IN :multiContenderContacts.keySet() AND OwnerId NOT IN :nonVipOwnerIds];
        Map<String, List<Contact>> contactsByEmail = new Map<String, List<Contact>>();
        for (Contact c : emailMatchedContacts) {
            if (!contactsByEmail.containsKey(c.Email)) contactsByEmail.put(c.Email, new List<Contact>()); 
            contactsByEmail.get(c.Email).add(c);           
        }
        Map<String, AssignmentRule__c> assignRuleByCustomerId=new Map<String, AssignmentRule__c>();
        for (Contact c : multiContenderContacts.values()) {
            Boolean emailRuleFound = false; String contactEmail = emailAddressByCustomerId.get(c.CustomerGuid__c);
            if (contactEmail != null && contactsByEmail.containsKey(contactEmail) && contactsByEmail.get(contactEmail).size() > 0) {
                for (Contact emailContact : contactsByEmail.get(contactEmail)) {
                    if (emailContact.CustomerGuid__c == c.CustomerGuid__c) continue;
                    for (AssignmentRule__c rule : assignmentRulesByProfileIdentifier.get(c.KAM_Profile_Identifier__c)){
                        if (rule.KAM_Profile__c == emailContact.KAM_Profile__c) {
                            assignRuleByCustomerId.put(c.CustomerGuid__c, rule); 
                            emailRuleFound = true; 
                            break; 
                        }
                    } 
                    if (emailRuleFound) break;
                }
            }
            
        }
        
        return assignRuleByCustomerId;
    }
    private static Map<String, AssignmentRule__c> getMultiContenderAssignmentRuleByCustomerId(Map<String, Contact> multiContenderContacts,Map<String, List<AssignmentRule__c>> assignmentRulesByProfileIdentifier,Set<Id> kamIds) {
        Map<String, Map<String, Country__c>> countriesByKey = Betsson_Contact_AssignmentUtility_SVC.getRowCountryMaps();
        Map<String, Country__c> countryById = countriesByKey.get('countryById');
        Map<String, Country__c> rowCountryById = countriesByKey.get('rowCountryById');
        Map<String, Country__c> rowCountryByName = countriesByKey.get('rowCountryByName');
        Map<Id, Brand__c> brandById=Betsson_Brand_SVC.getBrandsById();
        Map<String, AssignmentRule__c> ruleByCustomerId = new Map<String, AssignmentRule__c>();
        Map<String, List<AssignmentRule__c>> productSegmentRulesByCustomerId = getRelevantAssignmentRulesByCustomerId(multiContenderContacts, 'PRODUCT', brandById, countryById, rowCountryById);
        Map<String, Integer> PVIP_CountsByKAM = Betsson_Contact_AssignmentUtility_SVC.getContactCountsByKAM(kamIds, multiContenderContacts,pvip_RecordTypeId);
        Map<String, Integer> VIP_CountsByKAM = Betsson_Contact_AssignmentUtility_SVC.getContactCountsByKAM(kamIds, multiContenderContacts,userAccount_RecordTypeId);
        
        for (Contact c : multiContenderContacts.values()) {
            String guid = c.customerGuid__c;
            List<AssignmentRule__c> monthlyRules = assignmentRulesByProfileIdentifier.get(c.KAM_Profile_Identifier__c);
            if (monthlyRules == null || monthlyRules.isEmpty()) continue;
            List<AssignmentRule__c> productRules = productSegmentRulesByCustomerId.containsKey(guid) ? productSegmentRulesByCustomerId.get(guid) : new List<AssignmentRule__c>();
            Map<String, AssignmentRule__c> productRuleByCompoundKey = new Map<String, AssignmentRule__c>();
            for (AssignmentRule__c pr : productRules){
                if (pr.KAM_Profile__r != null) productRuleByCompoundKey.put(pr.CompoundKey__c + pr.KAM_Profile__r.Name, pr);
            }
            Boolean isPVIP=(c.RecordTypeId == pvip_RecordTypeId);
            String identifier = !String.isBlank(c.Product_Segment__c) ? Betsson_Contact_AssignmentUtility_SVC.buildUnifiedIdentifier_UserAccount(c, 'PRODUCT', Betsson_Contact_AssignmentUtility_SVC.getSegmentValue(c, 'PRODUCT') , countryById, brandById,rowCountryById):null;
            AssignmentRule__c selectedRule = null;
            Integer minCount = 2147483647;
            List<AssignmentRule__c> matchedProductRules = new List<AssignmentRule__c>();
            for (AssignmentRule__c rule : monthlyRules) {
                Id userId = rule.KAM_Profile__r != null ? rule.KAM_Profile__r.KAM__c : null;
                if (rule.Status__c == 'SUSPENDED' || userId == null) continue;
                
                String productKAMKey = (identifier != null && rule.KAM_Profile__r != null) ? identifier + rule.KAM_Profile__r.Name : null;
                if (productKAMKey != null && productRuleByCompoundKey.containsKey(productKAMKey)) {
                    matchedProductRules.add(rule);
                }
            }   
            if (!matchedProductRules.isEmpty()) {
                for (AssignmentRule__c rule : matchedProductRules) {
                    Id userId = rule.KAM_Profile__r.KAM__c;
                    Integer count = isPVIP? (PVIP_CountsByKAM.containsKey(userId) ? PVIP_CountsByKAM.get(userId) : 0) : (VIP_CountsByKAM.containsKey(userId) ? VIP_CountsByKAM.get(userId) : 0);
                        if (count < minCount) { minCount = count; selectedRule = rule; }
                }
            } else {
                for (AssignmentRule__c rule : monthlyRules) {
                    Id userId = rule.KAM_Profile__r != null ? rule.KAM_Profile__r.KAM__c : null;
                    if (rule.Status__c == 'SUSPENDED' || userId == null) continue;
                    Integer count = isPVIP? (PVIP_CountsByKAM.containsKey(userId) ? PVIP_CountsByKAM.get(userId) : 0) : (VIP_CountsByKAM.containsKey(userId) ? VIP_CountsByKAM.get(userId) : 0);
                        if (count < minCount) { minCount = count; selectedRule = rule; }
                }
            }
            if (selectedRule != null) ruleByCustomerId.put(guid, selectedRule);
        }
        return ruleByCustomerId;
    }
    public static Map<String, List<AssignmentRule__c>> getRelevantAssignmentRulesByCustomerId(Map<String, Contact> vipContactByCustomerId, String segmentType,Map<Id, Brand__c> brandById, Map<String, Country__c> countryById, Map<String, Country__c> rowCountryById) {
        
        Map<String, List<AssignmentRule__c>> rulesByCustomerId = new Map<String, List<AssignmentRule__c>>();
        Set<String> identifiers = new Set<String>();
        
        for (Contact con : vipContactByCustomerId.values()) {
            String segmentValue = Betsson_Contact_AssignmentUtility_SVC.getSegmentValue(con, segmentType);
            Boolean isPVIP=(con.RecordTypeId == pvip_RecordTypeId);
            if(isPVIP){
                if (Betsson_Contact_AssignmentUtility_SVC.isValidContact_PVIP(con, countryById, brandById)) {
                    identifiers.add(Betsson_Contact_AssignmentUtility_SVC.buildUnifiedIdentifier_PVIP(con, countryById, brandById,rowCountryById));
                }
                
            }else{
                if (Betsson_Contact_AssignmentUtility_SVC.isValidContact_UserAccount(con, countryById, brandById, segmentValue)) {
                    identifiers.add(Betsson_Contact_AssignmentUtility_SVC.buildUnifiedIdentifier_UserAccount(con, segmentType, segmentValue , countryById, brandById,rowCountryById));
                }
                
            }
            
        }
        List<AssignmentRule__c> rules = [SELECT KAM_Profile_Identifier__c,CompoundKey__c,RuleType__c, Country__c, Brand__c, KAM_Profile__r.Name,KAM_Profile__r.KAM__c, SegmentType__c, SegmentValue__c, Status__c, KAM_Profile__c FROM AssignmentRule__c WHERE KAM_Profile_Identifier__c IN :identifiers];
        
        for (Contact con : vipContactByCustomerId.values()) {
            Boolean isPVIP=(con.RecordTypeId == pvip_RecordTypeId);
            
            String guid = con.customerGuid__c, segmentValue =Betsson_Contact_AssignmentUtility_SVC.getSegmentValue(con, segmentType);
            Boolean isValidContact=isPVIP?Betsson_Contact_AssignmentUtility_SVC.isValidContact_PVIP(con, countryById, brandById):Betsson_Contact_AssignmentUtility_SVC.isValidContact_UserAccount(con, countryById, brandById, segmentValue);
            if (!String.isBlank(guid) && isValidContact) {
                
                String identifier =isPVIP?Betsson_Contact_AssignmentUtility_SVC.buildUnifiedIdentifier_PVIP(con, countryById, brandById, rowCountryById):Betsson_Contact_AssignmentUtility_SVC.buildUnifiedIdentifier_UserAccount(con, segmentType, segmentValue , countryById, brandById,rowCountryById);
                
                List<AssignmentRule__c> matched = new List<AssignmentRule__c>();
                for (AssignmentRule__c rule : rules){
                    if(((con.RecordTypeId == userAccount_RecordTypeId && rule.RuleType__c=='VIP')||(con.RecordTypeId == pvip_RecordTypeId && rule.RuleType__c=='PVIP')) && (rule.KAM_Profile_Identifier__c == identifier))matched.add(rule);
                } 
                if (!matched.isEmpty()) rulesByCustomerId.put(guid, matched);
            }
        }
        
        return rulesByCustomerId;
    }
    
    public static Contact getAssignedContact(Contact con,AssignmentRule__c rule) {
        con.OwnerId = rule.KAM_Profile__r.KAM__c;
        con.KAM_Profile__c = rule.KAM_Profile__c;
        con.KAM_Removal_TimeStamp__c=null;
        con.Previous_KAM__c=null;
        con.KAM_Assigned_At__c=system.now();
        con.KAM_Assignment_Count__c= (con.KAM_Assignment_Count__c!=null)?(con.KAM_Assignment_Count__c+1):1;
        if(con.RecordTypeId == UTIL_OrgSettings.getRecordTypeId_pvipOnContact() && con.PVIP_Assignment_Date__c==null){
            con.PVIP_Assignment_Date__c= datetime.now();
        }
        if (con.Next_Birthday__c != null && con.Next_Birthday__c <= Date.today()) {
            con.Next_Birthday__c    = rollForwardToFuture(con.Next_Birthday__c);
        }
        if (con.Next_Anniversary__c != null && con.Next_Anniversary__c <= Date.today()) {
            con.Next_Anniversary__c = rollForwardToFuture(con.Next_Anniversary__c);
        }
        return con;
    }   
    private static AssignmentRule__c resolvePreferredKeyAccountManager(Contact con,Map<String, Id> prefered_KAM_ID_BY_CustomerId, List<AssignmentRule__c> rules, Boolean isCCRM_User) {
        Map<Id, AssignmentRule__c> ruleByKAMUserId = new Map<Id, AssignmentRule__c>();
        for (AssignmentRule__c rule : rules){
            if (rule.KAM_Profile__r != null && rule.KAM_Profile__r.KAM__c != null) {
                ruleByKAMUserId.put(rule.KAM_Profile__r.KAM__c, rule); 
                ruleByKAMUserId.put(rule.KAM_Profile__c, rule); 
            }
        } 
        if (ruleByKAMUserId.containsKey(con.OwnerId)) return ruleByKAMUserId.get(con.OwnerId);
        Id preferredKAMId = prefered_KAM_ID_BY_CustomerId.get(con.CustomerGuid__c);
        if (preferredKAMId != null && ruleByKAMUserId.containsKey(preferredKAMId)) return ruleByKAMUserId.get(preferredKAMId);
        return null; 
    }
    private static Date rollForwardToFuture(Date originalDate) {
    if (originalDate == null) return null;

    Integer todayYear   = Date.today().year();
    Integer targetYear  = todayYear;

    // Build candidate date with current year
    Date candidate = Date.newInstance(targetYear, originalDate.month(), originalDate.day());

    // If candidate is today or in the past, calculate how many years to add
    if (candidate <= Date.today()) {
        Integer yearsToAdd = todayYear - originalDate.year() + 1;
        candidate = originalDate.addYears(yearsToAdd);
    }
    return candidate;
}

    
}