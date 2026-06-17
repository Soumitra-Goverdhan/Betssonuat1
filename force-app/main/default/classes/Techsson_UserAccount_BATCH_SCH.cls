/**
About
-----
Description: Scheduler  class for Techsson_UserAccount_BATCH

Create date: Dec 2023 Jyothirmai M

Details
-------


Update History
--------------


*/
public with sharing class Techsson_UserAccount_BATCH_SCH implements Schedulable{
    Date jobDate=Date.today().addDays(-1);
    Integer size=10000; 
    public Techsson_UserAccount_BATCH_SCH() {
        this(Date.today().addDays(-1),10000);
    }
    public Techsson_UserAccount_BATCH_SCH( Date jobDate) {
        this(jobDate,10000);
    }
    public Techsson_UserAccount_BATCH_SCH( Date jobDate,Integer size) {
        this.jobDate=jobDate;
        this.size=size;
    }
    public void execute(SchedulableContext SC) {
        Set<String> countries=new Set<String>();
        for(TechssonCountry__mdt tc:TechssonCountry__mdt.getAll().values()){
           if(!tc.DisableTechssonUserAccountBatch__c)countries.add(tc.DeveloperName);
        }
        if(!countries.isEmpty()){
            Techsson_UserAccount_BATCH tgb=new Techsson_UserAccount_BATCH(this.jobDate,countries,this.size);
            Database.executeBatch(tgb,10);
        }        
    }
}