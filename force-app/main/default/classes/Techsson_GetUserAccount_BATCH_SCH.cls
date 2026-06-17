/**
About
-----
Description: Scheduler  class for Techsson_GetUserAccount_BATCH

Create date: Dec 2023 Jyothirmai M

Details
-------


Update History
--------------


*/
public with sharing class Techsson_GetUserAccount_BATCH_SCH implements Schedulable{ 
    Set<String> countries=null;
    Integer batchSize=25;
    public Techsson_GetUserAccount_BATCH_SCH() {
        this(null,25);
    }
    public Techsson_GetUserAccount_BATCH_SCH(Set<String> countries,Integer batchSize) {
       this.countries=countries;
       this.batchSize=batchSize;
    }
    public void execute(SchedulableContext SC) {
        if(this.countries == null){
            this.countries=new Set<String>();
            for(TechssonCountry__mdt tc:TechssonCountry__mdt.getAll().values()){
               if(!tc.DisableTechssonGetUserAccountBatch__c)this.countries.add(tc.DeveloperName);
            }
        }
        if(!this.countries.isEmpty()){
            Techsson_GetUserAccount_BATCH tgb=new Techsson_GetUserAccount_BATCH(this.countries,this.batchSize);
            Database.executeBatch(tgb,batchSize);
        }
    }
}