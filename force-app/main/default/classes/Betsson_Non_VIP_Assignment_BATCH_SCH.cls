/**
About
-----
Description: Scheduler  class for Betsson_Non_VIP_Assignment_BATCH

Create date: May 2024 Jyothirmai M

Details
-------


Update History
--------------


*/
public with sharing class Betsson_Non_VIP_Assignment_BATCH_SCH implements Schedulable{
    public void execute(SchedulableContext SC) {
        Betsson_Non_VIP_Assignment_BATCH non_VIP_Batch=new Betsson_Non_VIP_Assignment_BATCH();
        Database.executeBatch(non_VIP_Batch,50);
    }
}