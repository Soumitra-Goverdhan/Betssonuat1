/**
About
-----
Description: Scheduler  class for Betsson_Contact_Notification_BATCH

Create date: Jan 2024 Jyothirmai M

Details
-------


Update History
--------------


*/
public with sharing class Betsson_Contact_Notification_BATCH_SCH implements Schedulable{
    Integer batchSize=5; 
    String Operation='';
    public Betsson_Contact_Notification_BATCH_SCH() {
        this('ANNIVERSARY_NOTIFICATION',5);
     }
    public Betsson_Contact_Notification_BATCH_SCH(String  Operation,Integer batchSize) {
        this.Operation=Operation;
        this.batchSize=batchSize;
    }
    public void execute(SchedulableContext SC) {
        Betsson_Contact_Notification_BATCH bcb=new Betsson_Contact_Notification_BATCH(this.Operation,this.batchSize);
        Database.executeBatch(bcb,this.batchSize);
    }
}