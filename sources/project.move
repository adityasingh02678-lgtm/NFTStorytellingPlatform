module MyModule::NFTStorytellingPlatform {
    use aptos_framework::signer;
    use aptos_framework::coin;
    use aptos_framework::aptos_coin::AptosCoin;
    use std::string::{Self, String};
    use std::vector;

    /// Struct representing an NFT Story with chapters and contributors
    struct NFTStory has store, key {
        title: String,              // Story title
        chapters: vector<String>,   // List of story chapters
        contributors: vector<address>, // Addresses of contributors
        total_rewards: u64,         // Total rewards distributed
        chapter_reward: u64,        // Reward per chapter contribution
    }

    /// Function to create a new NFT story with initial settings
    public fun create_story(
        creator: &signer, 
        title: String, 
        initial_chapter: String, 
        chapter_reward: u64
    ) {
        let creator_address = signer::address_of(creator);
        let chapters = vector::empty<String>();
        vector::push_back(&mut chapters, initial_chapter);
        
        let contributors = vector::empty<address>();
        vector::push_back(&mut contributors, creator_address);

        let story = NFTStory {
            title,
            chapters,
            contributors,
            total_rewards: 0,
            chapter_reward,
        };
        
        move_to(creator, story);
    }

    /// Function to contribute a new chapter and receive rewards
    public fun contribute_chapter(
        contributor: &signer,
        story_owner: &signer, 
        new_chapter: String
    ) acquires NFTStory {
        let contributor_address = signer::address_of(contributor);
        let owner_address = signer::address_of(story_owner);
        let story = borrow_global_mut<NFTStory>(owner_address);
        
        // Add the new chapter to the story
        vector::push_back(&mut story.chapters, new_chapter);
        vector::push_back(&mut story.contributors, contributor_address);
        
        // Transfer reward from story owner to contributor
        let reward = coin::withdraw<AptosCoin>(story_owner, story.chapter_reward);
        coin::deposit<AptosCoin>(contributor_address, reward);
        
        // Update total rewards distributed
        story.total_rewards = story.total_rewards + story.chapter_reward;
    }
}