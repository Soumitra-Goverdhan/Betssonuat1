public with sharing class Betsson_Brand_SVC {
    public static Map<Id,String> getBrandGroupById() {
        Map<Id,String> brandGroupById = new Map<Id,String>();
        for(Brand__c b : [SELECT Id, Name,Brand_Group__c FROM Brand__c ]){
          brandGroupById.put(b.Id,b.Brand_Group__c);
        }
        return brandGroupById;
    }
    public static Map<Id,Brand__c> getZecureBrands() {
        Map<ID, Brand__c> zecureBranbById = new Map<ID, Brand__c>([SELECT Id, Name FROM Brand__c where isZecureBrand__c=true]);
        return zecureBranbById;
    }
    public static Map<Id,Brand__c> getBrandsById() {
        Map<Id, Brand__c> branbById = new Map<ID, Brand__c>([SELECT Id, Name,CompoundKey__c ,Brand_Group__c FROM Brand__c where CompoundKey__c !=null]);
        return branbById;
    }
     public static Map<String,Id> getBrandIdByCompoundKey(Map<String,String> brandNameByCustomerId){
        Map<String,String> brandIdByName=new Map<String,String>();
        for(Brand__c b:[Select Id,Name,CompoundKey__c from Brand__c where CompoundKey__c IN:brandNameByCustomerId.values()]){
                brandIdByName.put(b.CompoundKey__c.toUpperCase(),b.Id);
        }
        return brandIdByName;
    }
     
}