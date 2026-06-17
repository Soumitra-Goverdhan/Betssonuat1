@isTest(SeeAllData=true)
public class TestCreateTasksForBulkEmails {
        
    //Contacts Exist for Emails
    static testMethod void TestCreateTasksForBulkEmailsExistingContacts(){
        Brand__c b = new Brand__c();
        b.Name = 'Betsson';
        insert b;
        
        Contact c= new Contact();
        c.FirstName = 'Tasha';
        c.LastName = 'Test Tasha';
        c.Brand_Name__c = b.Id;
        c.OwnerId = '00524000007TYghAAG';
        c.Is_Managed__c = true; 
        c.Email = 'tasha.attard@betssongroup.com';  
        insert c;   
        
        Contact c2= new Contact();
        c2.FirstName = 'Mary';
        c2.LastName = 'Test';
        c2.Brand_Name__c = b.Id;
        c2.OwnerId = '00524000007TYghAAG';
        c2.Is_Managed__c = true; 
        c2.Email = 'mary@gmail.com';    
        insert c2; 
        
        Bulk_Email__c be = new Bulk_Email__c();
        be.Mailing_List__c = 'tasha.attard@betssongroup.com\n mary@gmail.com';
        be.Brand__c = b.Id;
        be.Name = 'Testing';
        be.Description__c = 'Email1';
        be.OwnerId = '00524000007TYghAAG';
        be.User__c= '00524000007TYghAAG';
        insert be;
        
        try{
            Task[] t = [SELECT Id, Description FROM Task WHERE Subject = 'Bulk Email: Testing' AND OwnerId = '00524000007TYghAAG'];
            System.assertEquals(t.size(), 2);
            System.assertEquals(t[0].Description, 'Email1');
            System.assertEquals(t[1].Description, 'Email1');
        }
        catch(Exception e){}
        
    }     
    
}