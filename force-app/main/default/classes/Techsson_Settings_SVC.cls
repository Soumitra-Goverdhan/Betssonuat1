/**
About
-----
Description: Settings class Techsson classes.

Create date: fEB 2024 Jyothirmai M

Details
-------


Update History
--------------


*/
public with sharing class Techsson_Settings_SVC {
    Static List<TechssonRequestAttribute__mdt> techssonAttributes = [Select Id, MasterLabel,DeveloperName,Category__c,ContactObjectMappingField__c,ContactObjectMappingFieldType__c,Display_Name__c,RelatedCurrencyAttribute__c,Sort_Order__c,ValidateData__c from TechssonRequestAttribute__mdt ORDER BY Sort_Order__c ASC NULLS LAST];
    public Static Map<String, String> iconByCategory = new Map<String, String>{'General' => 'utility:user', 'Amounts' => 'utility:money','SelfExclusion'=>'utility:outcome','Communication'=>'utility:sender_email'};
    
    public static Set<String> getContactFieldsToValidate() {  
        Set<String> conFieldsToValidate=new Set<String>(); 
        for(TechssonRequestAttribute__mdt tra:techssonAttributes){
            if(tra.ValidateData__c)conFieldsToValidate.add(tra.ContactObjectMappingField__c);
        }
        return conFieldsToValidate;
    }
    public static Set<String> getTechssonAttributeskeys() {  
        Set<String> keys=new Set<String>(); 
        for(TechssonRequestAttribute__mdt tra:techssonAttributes){
            keys.add(tra.DeveloperName);
        }
        return keys;
    }
    public static Map<String, TechssonRequestAttribute__mdt> getTechssonAttributes() {  
        Map<String, TechssonRequestAttribute__mdt> techssonAttributesByDevName=new Map<String, TechssonRequestAttribute__mdt>(); 
        for(TechssonRequestAttribute__mdt tra:techssonAttributes){
            techssonAttributesByDevName.put(tra.DeveloperName,tra);
        }
        return techssonAttributesByDevName;
    }
    public Static Map<String, String> getCountryIdCountryCode(){
        Map<String, String> countryIdCountryCode=new Map<String, String>();
        for(Country__c c:[Select Id,Country_Code__c from Country__c]){
            countryIdCountryCode.put(c.Country_Code__c,c.Id);
        }
        return countryIdCountryCode;
    }
    public Static Map<String, String> getBrandIdByPlatformId(){
        Map<String, String> brandIdByPlatformId=new Map<String, String>();
        for(Brand__c b:[Select Id,Brand_ID_Platform__c from Brand__c]){
            brandIdByPlatformId.put(b.Brand_ID_Platform__c,b.Id);
        }
        return brandIdByPlatformId;
    }
}