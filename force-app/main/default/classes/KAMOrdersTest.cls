@isTest
public class KAMOrdersTest {
    
    public static User createUser(String alias, String FirstName, String lastName, String email,String DeveloperName, String username){
        
        Profile p = [Select Id from Profile where Name=:'System Administrator'];
        UserRole r = new UserRole(DeveloperName = DeveloperName, Name = 'MyCustomRole');
		insert r;
        
        User u = new User(UserRoleId = r.Id, Alias = alias, Email=email,EmailEncodingKey='UTF-8',FirstName = FirstName, LastName=lastName, LanguageLocaleKey='en_US', LocaleSidKey='en_US', ProfileId = p.Id,TimeZoneSidKey='America/Los_Angeles', UserName=username);
        insert u;
        return u;
    }

    public static Contact createContact(String lastName, String RecordTypeID, Account a){
        
        Contact c = new Contact(LastName = lastName, RecordTypeId = RecordTypeID, AccountId = a.ID );
        
        insert c;
        return c;
    }
    
    public static Account createAccount(String name, String RecordTypeID){
        
        Account a = new Account(Name = name, RecordTypeId = RecordTypeID);
        
        insert a;
        return a;
    }
    
    public static Brand__c createBrand(String brandName){
        
        Brand__c b = new Brand__c(Name =brandName);
        
		insert b;
		return b;        
    }
    
    @isTest
    public static void validateKAMOrders(){
      Test.startTest();
        
      User u3 = createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole2', 'dylan.agius.testclass@betssongroup.com');
      PermissionSet ps = [SELECT Id FROM PermissionSet WHERE Name = 'Merchandising_Administrator'];
      insert new PermissionSetAssignment(AssigneeId = u3.id, PermissionSetId = ps.Id);
      Brand__c brandRaceBets = new Brand__c();
      Account a = new Account();
      Contact cont = new Contact();
        
      System.runAs(u3){
          	a = createAccount('Test',Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
      		cont = createContact('Agius',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),a);
          	brandRaceBets = createBrand('Racebets');
          
            Setting__c setting= new Setting__c(Name='Main', MerchApproval__c=true, GiftApproval__c=true, approvalTreshold__c=30,orderEmail__c='dylan.agius@betssongroup.com',minOrderEmail__c='dylan.agius@betssongroup.com',kambudget__c=20,update_stock_Levels__c='dylan.agius@betssongroup.com');
    			insert setting;
        	Budget__c bud= new Budget__c(Allocated__c=100, Available__c=100, Key_Account_Manager__c=u3.id,Opening_Budget__c=10,PO_Number__c='dsad',Project_Codes__c='fsdfds',Remaining__c=100,Used__c=10,Date_assigned__c= Date.today());
				insert bud;
          	Supplier__c s = new Supplier__c(Email__c='dylan.agius@betssongroup.com', GDPR_Approved__c=true, Name='a');
				insert s;   
        	cart__c c=new cart__c(Customer__c=cont.id,KAM__c=u3.id, shipping_address__c='fsdfs', status__c='Draft');
        		insert c;
        	MOrder__c o= new MOrder__c(Customer__c=cont.id,Total__c=0, KAM__c=u3.id, shipping_address__c='fsdfs', cart__c=c.id);
     			insert o;
            cart__c c1=new cart__c(Customer__c=cont.id,KAM__c=u3.id, shipping_address__c='fsdfs', status__c='Draft');
        		insert c1;
        	MOrder__c o1= new MOrder__c(Customer__c=cont.id,Total__c=0, KAM__c=u3.id, shipping_address__c='fsdfs', cart__c=c1.id);
     			insert o1;
            cart__c c3=new cart__c(Customer__c=cont.id,KAM__c=u3.id, shipping_address__c='fsdfs', status__c='Draft');
        		insert c3;
        	MOrder__c o3= new MOrder__c(Customer__c=cont.id,Total__c=0, KAM__c=u3.id, shipping_address__c='fsdfs', cart__c=c3.id);
     			insert o3;
          
        	KAMOrders con= new KAMOrders(new ApexPages.StandardController(o));
        
        	con.ordId=o.Id;
        	con.rejectOrder();
        
        	cart__c c2=new cart__c(Customer__c=cont.id,KAM__c=u3.id, shipping_address__c='fsdfs', status__c='Draft');
        		insert c2;
        	MOrder__c o2= new MOrder__c(Customer__c=cont.id,Total__c=0, KAM__c=u3.id, shipping_address__c='fsdfs', cart__c=c.id);
        		insert o2;
            Item_Type__c t= new Item_Type__c(Name='test');
				insert t;
        	Item__c item= new Item__c(Supplier__c=s.Id, Name='test', quantity__c=50, Active__c=true, Model_number__c='qq', price__c=5.50, brand__c=brandRaceBets.id,Item_Type__c=t.Id,Minimum_Level__c=5);
				insert item;
        	OrderItem__c oi= new OrderItem__c(item__c=item.Id, quantity__c=1, order__c=o2.Id);
        		insert oi;
          
        	KAMOrders con2= new KAMOrders(new ApexPages.StandardController(o2));
        
        	con2.ordId=o2.Id;
        	con2.approveOrder();
        }
        Test.stopTest();
    }   
}