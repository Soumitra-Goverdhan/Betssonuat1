/**
About
-----
Description: Scheduler  class for Betsson_Contact_Assignment_BATCH

Create date: Oct 2025 Jyothirmai M

Details
-------


Update History
--------------


*/
public with sharing class Betsson_Contact_Assignment_BATCH_SCH implements Schedulable{
    public void execute(SchedulableContext SC) {
        Betsson_Contact_Assignment_BATCH VIP_Batch=new Betsson_Contact_Assignment_BATCH();
        Database.executeBatch(VIP_Batch,50);
    }
}