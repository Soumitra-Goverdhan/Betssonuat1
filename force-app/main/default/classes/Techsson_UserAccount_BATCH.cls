/**
About
-----
Description: Batch class to get contacts segemnt updated to VIP, VIP_KeyAccount,VIP_Diamond  on particualr given date.

Create date: Dec 2023 Jyothirmai M

Details
-------


Update History
--------------


*/
public with sharing class Techsson_UserAccount_BATCH  implements Database.Batchable<Contact>,Database.AllowsCallouts{
    Static Map<String, TechssonRequestAttribute__mdt> techssonAttributes = TechssonRequestAttribute__mdt.getAll();
    Static Map<String, TechssonCountry__mdt> techssonCountries = TechssonCountry__mdt.getAll();
    Private Static String TECHSSON_ENDPOINT='callout:Techsson/customer360/data/_search';
    Static String preUserAccount_Contact_RecordTypeId=Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Pre_User_Account').getRecordTypeId();
    Static String userAccount_Contact_RecordTypeId=Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Users_Accounts').getRecordTypeId(); 
    String country=null;
    Date jobDate=null;
    Integer size=10000;
    Public Set<String> countries=new Set<String>();
    public Techsson_UserAccount_BATCH(Set<String> countries) {
        this(Date.today(),countries,null);
    }
    public Techsson_UserAccount_BATCH( Date jobDate,Set<String> countries) {
        this(jobDate,countries,null);
    }   
    public Techsson_UserAccount_BATCH( Date jobDate,Set<String> countries,Integer size) {
        this.countries=countries;
        this.country=new List<String>(this.countries)[0];
        this.jobDate=jobDate;
        this.size=size;
    }
    public Iterable<Contact> start(Database.BatchableContext BC){
        Set<String> brands=techssonCountries.containsKey(this.country) ? new Set<String>(techssonCountries.get(this.country).BrandNames__c.split(',')):new Set<String>();
        String requestBody=getRequestPayload(this.country,this.jobDate,brands,this.size);
        System.debug(':::::requestBody::::::::::::::'+requestBody);
        HttpResponse response= Betsson_HTTP_Request_SVC.executeCallout(TECHSSON_ENDPOINT,'POST',null,requestBody);
        System.debug(':::::response::::::::::::::'+response.getBody());
        Map<String,Contact> contactByGUID = Techsson_UserAccount_SVC.getUserAccountByCustomerId(response.getBody());  
        
        return contactByGUID.values();
    }
    
    public void execute(Database.BatchableContext BC, List<Contact> conRecords){  
        if(conRecords != null && (!conRecords.isEmpty())){
            Map<String,Contact> contactByGUID=new Map<String,Contact>();
            for(Contact c:conRecords){
                contactByGUID.put(c.customerGuid__c,c);
            }     
            if(!contactByGUID.isEmpty()){                
                Set<String> contactKeys=new Set<String>();
                for(Contact c: [Select Id,customerGuid__c from Contact Where customerGuid__c IN:contactByGUID.keySet()]){
                    contactKeys.add(c.customerGuid__c);
                }
                for(String key:contactByGUID.keySet()){ 
                     if(!contactKeys.contains(key)){
                        contactByGUID.get(key).RecordTypeId=preUserAccount_Contact_RecordTypeId;
                        contactByGUID.get(key).LastName=key;
                     }                  
                }
                System.debug(':::::contactByGUID::UPSERT::::::::::::'+contactByGUID);
                if(!contactByGUID.isEmpty())Database.upsert(contactByGUID.values(), Contact.FIELDS.customerGuid__c, false);
            }          
        } 
    }
    
    public void finish(Database.BatchableContext BC){
        if(this.countries.contains(country))this.countries.remove(country);
        if(!this.countries.isEmpty()){
            Techsson_UserAccount_BATCH tgb=new Techsson_UserAccount_BATCH(this.jobDate,this.countries,this.size);
            Database.executeBatch(tgb,1);
        }
    } 
    public static String getRequestPayload(String country, Date jobDate,Set<String> brands,Integer size){
        Set<String> techssonAttributes=techssonAttributes.keySet();
        Map<String,Object> requestParameters=new Map<String,Object>(); 
        
        List<Object> must_matchObjects=new List<Object>();
        if(!brands.isEmpty()){
            if(brands.size() == 1){
                for(String br:brands)must_matchObjects.add(new map<string,Object>{'match'=> new map<String,String>{'brandname'=> br}});
            }else if(brands.size() > 1){
                List<Object> brand_should_matchObjects=new List<Object>();               
                for(String br:brands)brand_should_matchObjects.add(new map<string,Object>{'match'=> new map<String,String>{'brandname'=> br}});
                must_matchObjects.add(new map<string,Object>{'bool'=> new map<string,Object>{'should'=> brand_should_matchObjects}});
            }         
        }
        List<Object> segment_should_matchObjects=new List<Object>();
        segment_should_matchObjects.add(new map<string,Object>{'match'=> new map<String,String>{'customersegmentvalue'=> 'VIP'}});
        segment_should_matchObjects.add(new map<string,Object>{'match'=> new map<String,String>{'customersegmentvalue'=> 'VIP_KeyAccount'}});
        segment_should_matchObjects.add(new map<string,Object>{'match'=> new map<String,String>{'customersegmentvalue'=> 'VIP_Diamond'}}); 

        must_matchObjects.add(new map<string,Object>{'bool'=> new map<string,Object>{'should'=> segment_should_matchObjects}});

        must_matchObjects.add(new map<string,Object>{'match'=> new map<String,String>{'country'=> country}});
        
        if(jobDate != null)must_matchObjects.add(new map<string,Object>{'match'=> new map<String,String>{'latestupdatedsegmentation'=> String.valueOf(datetime.newInstance(jobDate.year(), jobDate.month(), jobDate.day()))}});
        
        requestParameters.put('query',new map<string,Object>{'bool'=> new map<string,Object>{'must'=> must_matchObjects}} );
        
        if(size != null)requestParameters.put('size',size);
        requestParameters.put('sort', new map<String,String>{'latestupdatedsegmentation'=> 'desc'});
        requestParameters.put('_source',techssonAttributes);
               
        
        return JSON.serialize(requestParameters);
    }
}