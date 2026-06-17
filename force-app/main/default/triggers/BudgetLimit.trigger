trigger BudgetLimit on Budget__c (after update) {
	List<Setting__c> s=[Select kambudget__c from Setting__c where name='Main' ] ;
    for (Budget__c b : Trigger.new) 
    {
		if(b.Remaining__c==0)
        { 
            List<User> i=[select ManagerId,Name from User where id=:b.Key_Account_Manager__c];
        	ConnectApi.FeedElement feedElement = ConnectApi.ChatterFeeds.postFeedElement(Network.getNetworkId(), i[0].ManagerId, ConnectApi.FeedElementType.FeedItem, 'Budget for KAM '+i[0].Name+' has finished.');

        }
        else if(b.Remaining__c <= s[0].kambudget__c )
        { 
            List<User> i=[select ManagerId,Name from User where id=:b.Key_Account_Manager__c];
        	ConnectApi.FeedElement feedElement = ConnectApi.ChatterFeeds.postFeedElement(Network.getNetworkId(), i[0].ManagerId, ConnectApi.FeedElementType.FeedItem, 'KAM '+i[0].Name+' has €'+b.Remaining__c+' remaining in his/her budget.');

        }

    }
}