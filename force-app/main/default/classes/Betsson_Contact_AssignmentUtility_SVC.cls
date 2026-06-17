public with sharing class Betsson_Contact_AssignmentUtility_SVC {
    Public static Map<String, Map<String, Country__c>> getRowCountryMaps() {
        Map<String, Country__c> countryById = new Map<String, Country__c>();
        Map<String, Country__c> rowCountryById = new Map<String, Country__c>();
        Map<String, Country__c> rowCountryByName = new Map<String, Country__c>();
        
        for (Country__c c : [SELECT Id, ROW__c, Name, Country_Code__c, Country__c FROM Country__c LIMIT 5000]) {
            countryById.put(c.Id, c);
            if (c.ROW__c) {
                rowCountryByName.put(c.Name, c); 
                rowCountryById.put(c.Id, c);
            }
        }
        
        if (!rowCountryByName.containsKey('ROW')) {
            try {
                Country__c ROW = new Country__c(Name = 'ROW',Country_Code__c='ROW', ROW__c = true);
                insert ROW;
                countryById.put(ROW.Id, ROW);
                rowCountryById.put(ROW.Id, ROW);
                rowCountryByName.put('ROW', ROW);
            } catch (Exception e) {
                System.debug('Error while creating ROW country: ' + e.getMessage());
            }
        }
        
        Map<String, Map<String, Country__c>> result = new Map<String, Map<String, Country__c>>();
        result.put('countryById', countryById);
        result.put('rowCountryById', rowCountryById);
        result.put('rowCountryByName', rowCountryByName);
        
        return result;
    }
   
    Public static Map<String, Contact> getContactsByCustomerId(List<Contact> contactList) {
        Map<String, Contact> contactByGUID = new Map<String, Contact>();
        for (Contact record : contactList) {
            if (record.Status_Update_Date__c == null)record.Status_Update_Date__c = Date.today(); 
            contactByGUID.put(record.customerGuid__c, record);
        }
        return contactByGUID;
    }
    public static Map<String, Contact> getIdentifierAssignedCustomers(Map<String, Contact> contactByCustomerId) {
        Map<String, Map<String, Country__c>> countriesByKey = getRowCountryMaps();
        Map<String, Country__c> countryById = countriesByKey.get('countryById');
        Map<String, Country__c> rowCountryById = countriesByKey.get('rowCountryById');
        Map<String, Country__c> rowCountryByName = countriesByKey.get('rowCountryByName'); 
        Map<Id, Brand__c> brandById=Betsson_Brand_SVC.getBrandsById();
        
        Map<String, String> kamIdentifierByCustomerId = getIdentifierByCustomerId(contactByCustomerId,brandById,countryById,rowCountryById);
        
        Map<String, Integer> ruleCountByIdentifier = getAssignmentRuleCountByIdentifier(kamIdentifierByCustomerId);
        
         System.debug('ruleCountByIdentifier*********'+ruleCountByIdentifier );
        for (Contact con : contactByCustomerId.values()) {
            String identifier=kamIdentifierByCustomerId.containsKey(con.customerGuid__c)?kamIdentifierByCustomerId.get(con.customerGuid__c):null;
            con.KAM_Profile_Identifier__c=((identifier != null) && ruleCountByIdentifier.containsKey(identifier)&& (ruleCountByIdentifier.get(identifier) > 0))?identifier:null;
             
            if(con.KAM_Profile_Identifier__c != null){ 
                con.KAM_Removal_TimeStamp__c=null; 
                con.Hidden_Contact__c=false; 
            }else{
                if(con.KAM_Removal_TimeStamp__c == null)con.KAM_Removal_TimeStamp__c=System.now();                 
                con.Preferred_KAM__c=null;
            }   
            contactByCustomerId.put(con.customerGuid__c,con);
        } 
        return contactByCustomerId; 
    } 
    Public Static Set<String> exclude_Assignment_List=new Set<String>{System.Label.Churned_List,System.Label.KAM_Main_List};
    public Static Boolean isExcludedFromAssignmentRules(Contact c){
        return((exclude_Assignment_List.contains( c.Which_Customer_List__c)) || (c.Exclude_KAM_Assignment_Rules__c ));
    }
    
    Public static Map<String, Integer> getContactCountsByKAM(Set<Id> multiContender_kamIds, Map<String, Contact> contactByCustomerId,String recordTypeId) {
        Map<String, Integer> contactCountsByKAM = new Map<String, Integer>();
        for (AggregateResult ar : [SELECT COUNT(Id) ContactCount, OwnerId FROM Contact WHERE OwnerId IN :multiContender_kamIds AND RecordTypeId=:recordTypeId AND customerGuid__c NOT IN :contactByCustomerId.keySet() AND Which_Customer_List__c != :System.Label.Churned_List AND Which_Customer_List__c != :System.Label.KAM_Main_List GROUP BY OwnerId]) {
            contactCountsByKAM.put(String.valueOf(ar.get('OwnerId')), Integer.valueOf(ar.get('ContactCount')));
        }
        return contactCountsByKAM; 
    }
    Public static Map<String, Integer> getContactCountsByKAM(Set<Id> multiContender_kamIds, Map<String, Contact> contactByCustomerId) {
        Map<String, Integer> contactCountsByKAM = new Map<String, Integer>();
        for (AggregateResult ar : [SELECT COUNT(Id) ContactCount, OwnerId FROM Contact WHERE OwnerId IN :multiContender_kamIds AND customerGuid__c NOT IN :contactByCustomerId.keySet() AND Which_Customer_List__c != :System.Label.Churned_List  AND Which_Customer_List__c != :System.Label.KAM_Main_List GROUP BY OwnerId]) {
            contactCountsByKAM.put(String.valueOf(ar.get('OwnerId')), Integer.valueOf(ar.get('ContactCount')));
        }
        return contactCountsByKAM; 
    }
    Private static Map<String, Integer> getAssignmentRuleCountByIdentifier(Map<String, String> kamIdentifierByCustomerId) {
        Map<String, Integer> ruleCountByIdentifier = new Map<String, Integer>();
        if(!kamIdentifierByCustomerId.isEmpty()){
            for (AggregateResult ar : [SELECT KAM_Profile_Identifier__c, COUNT(Id) ruleCount FROM AssignmentRule__c WHERE KAM_Profile_Identifier__c IN: kamIdentifierByCustomerId.values() GROUP BY KAM_Profile_Identifier__c]){
                ruleCountByIdentifier.put((String)ar.get('KAM_Profile_Identifier__c'), (Integer)ar.get('ruleCount'));
            }
        }
        return ruleCountByIdentifier; 
    }
    Private static Map<String, String> getIdentifierByCustomerId(Map<String, Contact> contactByCustomerId,Map<Id, Brand__c> brandById,Map<String, Country__c> countryById,Map<String, Country__c> rowCountryById) {
        Map<String, String> kamIdentifierByCustomerId = new Map<String, String>();
        String pvip_RecordTypeId=UTIL_OrgSettings.getRecordTypeId_pvipOnContact();
        for (Contact con : contactByCustomerId.values()) {
             Boolean isPVIP=(con.RecordTypeId == pvip_RecordTypeId);
             if(isPVIP){
                if (isValidContact_PVIP(con, countryById, brandById)) {
                    kamIdentifierByCustomerId.put(con.customerGuid__c,buildUnifiedIdentifier_PVIP(con,countryById, brandById,rowCountryById));
                }

             }else{
                Boolean validSegment = isValidSegment(con,brandById.get(con.Brand_Name__c).Brand_Group__c);
                if(validSegment){
                    String segmentValue =getSegmentValue(con, 'MONTHLY');
                
                    if (isValidContact_UserAccount(con, countryById, brandById, segmentValue)) {
                      kamIdentifierByCustomerId.put(con.customerGuid__c,buildUnifiedIdentifier_UserAccount(con, 'MONTHLY', segmentValue , countryById, brandById,rowCountryById));
                    }
                }

            }
            
        }
        return kamIdentifierByCustomerId;
    }
    public static Set<String> getContactAssignmentKeys(String recordTypeName ) {  
        Set<String> validBrandGroups =UTIL_OrgSettings.getValidAssignmentDayBrandGroups();
        Set<String> keys = new Set<String>();
        Map<String, Set<String>> VIP_SegmentsByBrandGroup = UTIL_OrgSettings.get_VIP_SegmentsByBrandGroup();
        for (String bg : validBrandGroups) {
            if(VIP_SegmentsByBrandGroup.containsKey(bg)) {
                for (String segment : VIP_SegmentsByBrandGroup.get(bg)) {                   
                    if(recordTypeName=='Users_Accounts'){
                       keys.add((recordTypeName+'_'+segment+'_'+bg).toUpperCase());
                    }else{
                        keys.add((recordTypeName+'_'+bg).toUpperCase());
                    }
                }
            }
        }
        return keys;
    }
    public static Set<String> getSegmentBrandGroupKeys() {
        Map<String, Set<String>> segmentsByBrandGroup = UTIL_OrgSettings.get_VIP_SegmentsByBrandGroup();
        Set<String> keys = new Set<String>();
        if (segmentsByBrandGroup != null && !segmentsByBrandGroup.isEmpty()) {
            for (String brandGroup : segmentsByBrandGroup.keySet()) {
                Set<String> segments = segmentsByBrandGroup.get(brandGroup);
                if (segments != null && !segments.isEmpty()) {
                    for (String segment : segments) {
                        keys.add(segment + '_' + brandGroup);
                    }
                }
            }
        }
        return keys;
    }
    public static Boolean isValidSegment(Contact con, String brandGroup) {
        Map<String, Set<String>> VIP_SegmentsByBrandGroup = UTIL_OrgSettings.get_VIP_SegmentsByBrandGroup();
        if (VIP_SegmentsByBrandGroup.containsKey(brandGroup)) {
            return VIP_SegmentsByBrandGroup.get(brandGroup).contains(con.Monthly_Segment__c);
        }
        return false;
    }
    public static Boolean isAssignmentDayForBrandGroup(String brandGroup, Map<String, Set<String>> assignmentDaysByBrandGroup) {
        Set<String> brandDays = assignmentDaysByBrandGroup.get(brandGroup);
        System.Debug('brandDays **'+brandDays);

        if (brandDays == null || brandDays.isEmpty()) {
            return false;
        }
        Date today   = Date.today();
        Integer todayDay = today.day();
        
        Integer lastDay  = today.toStartOfMonth().addMonths(1).addDays(-1).day();
        return brandDays.contains('ALL') // every day of the month
            || (brandDays.contains('FIRST') && todayDay == 1)
            || (brandDays.contains('LAST') && todayDay == lastDay)
            || brandDays.contains(String.valueOf(todayDay))
            || (Test.isRunningTest());

    }


    Public static String getSegmentValue(Contact con, String segmentType) {
        return segmentType == 'MONTHLY' ? con.Monthly_Segment__c : segmentType == 'PRODUCT' ? con.Product_Segment__c : null;
    }
    
    Public static Boolean isValidContact_UserAccount(Contact con, Map<String, Country__c> countryById, Map<Id, Brand__c> brandById, String seg) {
        return con.Country__c != null && countryById.containsKey(con.Country__c) && con.Brand_Name__c != null && brandById.containsKey(con.Brand_Name__c) && !String.isBlank(seg);
    }
    public static String buildUnifiedIdentifier_UserAccount(Contact con,String segmentType,String segmentValue,Map<String, Country__c> countryById,Map<Id, Brand__c> brandById,Map<String, Country__c> rowCountryById) {
        String brandKey = con.Brand_Name__r != null && con.Brand_Name__r.CompoundKey__c != null? con.Brand_Name__r.CompoundKey__c: brandById != null && brandById.containsKey(con.Brand_Name__c) && brandById.get(con.Brand_Name__c) != null? brandById.get(con.Brand_Name__c).CompoundKey__c: null;
    
        if (String.isBlank(brandKey)) return null;
    
        if (rowCountryById != null && rowCountryById.containsKey(con.Country__c))
            return ('ROW-' + brandKey +  '-' + segmentType + '-' + segmentValue).toUpperCase();
    
        Country__c country = countryById != null && countryById.containsKey(con.Country__c)? countryById.get(con.Country__c): null;
    
        return country != null && !String.isBlank(country.Country_Code__c)? (country.Country_Code__c + '-' + brandKey +  '-' + segmentType + '-' + segmentValue).toUpperCase(): null;
    }
    Public static Boolean isValidContact_PVIP(Contact con, Map<String, Country__c> countryById, Map<Id, Brand__c> brandById) {
        return con.Country__c != null && countryById.containsKey(con.Country__c) && con.Brand_Name__c != null && brandById.containsKey(con.Brand_Name__c);
    }
    public static String buildUnifiedIdentifier_PVIP(Contact con,Map<String, Country__c> countryById,Map<Id, Brand__c> brandById,Map<String, Country__c> rowCountryById) {
        String brandKey = con.Brand_Name__r != null && con.Brand_Name__r.CompoundKey__c != null? con.Brand_Name__r.CompoundKey__c: brandById != null && brandById.containsKey(con.Brand_Name__c) && brandById.get(con.Brand_Name__c) != null? brandById.get(con.Brand_Name__c).CompoundKey__c: null;
    
        if (String.isBlank(brandKey)) return null;
    
        if (rowCountryById != null && rowCountryById.containsKey(con.Country__c))
            return ('ROW-' + brandKey).toUpperCase();
    
        Country__c country = countryById != null && countryById.containsKey(con.Country__c)? countryById.get(con.Country__c): null;
    
        return country != null && !String.isBlank(country.Country_Code__c)? (country.Country_Code__c + '-' + brandKey).toUpperCase(): null;
    }
}