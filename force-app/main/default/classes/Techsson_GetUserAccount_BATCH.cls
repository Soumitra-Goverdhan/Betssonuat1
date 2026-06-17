/**
About
-----
Description: Batch class to get User Account attributes from Big data / Customer 360 for the existing contacts in Salesforce.
It works majorly on Value segment, can be enhanced to get all the attributes.
Batch works on for the contacts from countries specified in metadata TechssonCountry__mdt.

Create date: Dec 2023 Jyothirmai M

Details
-------


Update History
--------------


*/
public with sharing class Techsson_GetUserAccount_BATCH  implements Database.Batchable<sObject>,Database.AllowsCallouts{
    Static Map<String, TechssonRequestAttribute__mdt> techssonAttributes = TechssonRequestAttribute__mdt.getAll();
    Static Map<String, TechssonCountry__mdt> techssonCountries = TechssonCountry__mdt.getAll();
    Static String userAccount_RecordTypeId=UTIL_OrgSettings.getRecordTypeId_UserAccountsOnContact();
    Private Static String TECHSSON_ENDPOINT='callout:Techsson/customer360/data/_search';
    String country=null;
    Set<String> countries=new Set<String>();
    Integer batchSize=25;
    Boolean fetchOrphanContacts=false;
    public Techsson_GetUserAccount_BATCH() {
        this(null,25,false);
    }
    public Techsson_GetUserAccount_BATCH(boolean fetchOrphanContacts) {
        this(null,25,fetchOrphanContacts);
    }
    public Techsson_GetUserAccount_BATCH(Set<String> countries,Integer batchSize) {
        this(countries,batchSize,false);
    }
    public Techsson_GetUserAccount_BATCH(Set<String> countries,Integer batchSize,Boolean fetchOrphanContacts) {
        this.countries=countries;
        this.batchSize=batchSize;
        this.country=((countries != null) && (!countries.isEmpty())) ? new List<String>(countries)[0] : null;
        this.fetchOrphanContacts=fetchOrphanContacts;
     }
    public Database.QueryLocator start(Database.BatchableContext BC){
        String userAccount_RecordTypeId=UTIL_OrgSettings.getRecordTypeId_UserAccountsOnContact();
        String soqlQuery='SELECT ID,Value_Segment__c,customerGuid__c FROM Contact where RecordTypeId=:userAccount_RecordTypeId ';
        if(fetchOrphanContacts){
            soqlQuery +=' AND (Country__c =null OR Brand_Name__c =null) ';
        }else{
            Set<String> VIP_Segments=new Set<String>{'VIP','VIP_KeyAccount','VIP_Diamond'};   
            Boolean getOnlyVIP= (techssonCountries.containsKey(this.country)) ? techssonCountries.get(this.country).GetOnlyVIPs__c :False;    
            if(getOnlyVIP)soqlQuery +=' AND Value_Segment__c IN:VIP_Segments ';
    
            String processingCountry=this.country;
            if(this.country != null)soqlQuery +=' AND Country__r.Country_Code__c=:processingCountry';
        }       

        soqlQuery +=' AND ZecureContact__c =false AND customerGuid__c !=null';
        System.debug('soqlQuery********'+soqlQuery);
        return Database.getQueryLocator(soqlQuery);
    }
    
    public void execute(Database.BatchableContext BC, List<Contact> contacts){  
        List<String> customerIds=new List<String>();
        for(Contact c:contacts)customerIds.add(c.customerGuid__c.toLowerCase());
        String requestBody=Techsson_UserAccount_SVC.getRequestPayload(customerIds);
        System.debug(':::::requestBody::::::::::::::'+requestBody);
        HttpResponse response= Betsson_HTTP_Request_SVC.executeCallout(TECHSSON_ENDPOINT,'POST',null,requestBody);
        Map<String,Contact> contactByGUID = Techsson_UserAccount_SVC.getUserAccountByCustomerId(response.getBody());  
        if(!contactByGUID.isEmpty())Database.upsert(contactByGUID.values(), Contact.FIELDS.customerGuid__c, false);
    }
    
    public void finish(Database.BatchableContext BC){
        if(country != null && this.countries.contains(country))this.countries.remove(country);
        if((countries != null) && (!countries.isEmpty())){
            Database.executeBatch(new Techsson_GetUserAccount_BATCH(this.countries,this.batchSize),50);
        }else if(!this.fetchOrphanContacts){
            Techsson_GetUserAccount_BATCH tgb=new Techsson_GetUserAccount_BATCH(!this.fetchOrphanContacts);
            Database.executeBatch(tgb,batchSize);
        }
    }
}