import '../models/skill.dart';
import '../models/event.dart';
import '../models/team.dart';
import '../models/user.dart';
import '../models/role_slot.dart';
import '../models/team_member.dart';

class MockDataService {
  static List<Skill> getAvailableSkills() {
    return [
      const Skill(id: '1', name: 'Flutter', category: 'Frontend'),
      const Skill(id: '2', name: 'React', category: 'Frontend'),
      const Skill(id: '3', name: 'Python', category: 'Backend'),
      const Skill(id: '4', name: 'FastAPI', category: 'Backend'),
      const Skill(id: '5', name: 'Node.js', category: 'Backend'),
      const Skill(id: '6', name: 'PostgreSQL', category: 'Database'),
      const Skill(id: '7', name: 'MongoDB', category: 'Database'),
      const Skill(id: '8', name: 'UI/UX Design', category: 'Design'),
      const Skill(id: '9', name: 'Machine Learning', category: 'AI/ML'),
      const Skill(id: '10', name: 'DevOps', category: 'Infrastructure'),
      const Skill(id: '11', name: 'Docker', category: 'Infrastructure'),
      const Skill(id: '12', name: 'Figma', category: 'Design'),
      const Skill(id: '13', name: 'TypeScript', category: 'Frontend'),
      const Skill(id: '14', name: 'GraphQL', category: 'Backend'),
      const Skill(id: '15', name: 'AWS', category: 'Cloud'),
    ];
  }

  static List<Event> getEvents() {
    return [
      Event(
        id: 'evt1',
        name: 'TechHack 2026',
        description: 'Annual technology hackathon focused on innovative solutions',
        startDate: DateTime(2026, 3, 15),
        endDate: DateTime(2026, 3, 17),
        location: 'San Francisco, CA',
      ),
      Event(
        id: 'evt2',
        name: 'AI Innovation Challenge',
        description: 'Build AI-powered applications to solve real-world problems',
        startDate: DateTime(2026, 4, 10),
        endDate: DateTime(2026, 4, 12),
        location: 'New York, NY',
      ),
      Event(
        id: 'evt3',
        name: 'WebDev Summit Hackathon',
        description: 'Create cutting-edge web applications',
        startDate: DateTime(2026, 5, 20),
        endDate: DateTime(2026, 5, 22),
        location: 'Austin, TX',
      ),
      Event(
        id: 'evt4',
        name: 'Mobile App Challenge',
        description: 'Design and build innovative mobile applications',
        startDate: DateTime(2026, 6, 5),
        endDate: DateTime(2026, 6, 7),
        location: 'Seattle, WA',
      ),
    ];
  }

  static List<User> getSampleUsers() {
    final skills = getAvailableSkills();
    return [
      User(
        id: 'user1',
        email: 'alex@example.com',
        name: 'Alex Johnson',
        skills: [skills[0], skills[3], skills[5]],
        availabilityHours: 6.0,
        commitmentLevel: 'High',
        githubUsername: 'alexj',
      ),
      User(
        id: 'user2',
        email: 'sarah@example.com',
        name: 'Sarah Chen',
        skills: [skills[1], skills[4], skills[12]],
        availabilityHours: 4.0,
        commitmentLevel: 'Medium',
        githubUsername: 'sarahc',
      ),
      User(
        id: 'user3',
        email: 'mike@example.com',
        name: 'Mike Rodriguez',
        skills: [skills[7], skills[11]],
        availabilityHours: 8.0,
        commitmentLevel: 'High',
        githubUsername: 'mikez',
      ),
      User(
        id: 'user4',
        email: 'emily@example.com',
        name: 'Emily Watson',
        skills: [skills[8], skills[2], skills[3]],
        availabilityHours: 5.0,
        commitmentLevel: 'Medium',
        githubUsername: 'emilyw',
      ),
      User(
        id: 'user5',
        email: 'david@example.com',
        name: 'David Kim',
        skills: [skills[9], skills[10], skills[14]],
        availabilityHours: 7.0,
        commitmentLevel: 'High',
        githubUsername: 'davidk',
      ),
    ];
  }

  static List<Team> getSampleTeams(String eventId) {
    final skills = getAvailableSkills();
    final users = getSampleUsers();

    return [
      Team(
        id: 'team1',
        name: 'AI Innovators',
        eventId: eventId,
        leaderId: 'user1',
        matchPercentage: 85.0,
        roleSlots: [
          RoleSlot(
            id: 'slot1',
            title: 'Frontend Developer',
            requiredSkills: [skills[0], skills[1]],
            minCommitment: 'Medium',
            filled: true,
            filledByUserId: 'user1',
          ),
          RoleSlot(
            id: 'slot2',
            title: 'Backend Developer',
            requiredSkills: [skills[3], skills[5]],
            minCommitment: 'High',
            filled: false,
          ),
          RoleSlot(
            id: 'slot3',
            title: 'UI/UX Designer',
            requiredSkills: [skills[7], skills[11]],
            minCommitment: 'Medium',
            filled: false,
          ),
        ],
        members: [
          TeamMember(
            user: users[0],
            roleId: 'slot1',
            matchPercentage: 92.0,
            status: 'accepted',
          ),
        ],
      ),
      Team(
        id: 'team2',
        name: 'Web Warriors',
        eventId: eventId,
        leaderId: 'user2',
        matchPercentage: 78.0,
        roleSlots: [
          RoleSlot(
            id: 'slot4',
            title: 'Full Stack Developer',
            requiredSkills: [skills[1], skills[4], skills[12]],
            minCommitment: 'High',
            filled: true,
            filledByUserId: 'user2',
          ),
          RoleSlot(
            id: 'slot5',
            title: 'Database Specialist',
            requiredSkills: [skills[5], skills[6]],
            minCommitment: 'Medium',
            filled: false,
          ),
        ],
        members: [
          TeamMember(
            user: users[1],
            roleId: 'slot4',
            matchPercentage: 88.0,
            status: 'accepted',
          ),
        ],
      ),
      Team(
        id: 'team3',
        name: 'Cloud Architects',
        eventId: eventId,
        leaderId: 'user5',
        matchPercentage: 92.0,
        roleSlots: [
          RoleSlot(
            id: 'slot6',
            title: 'DevOps Engineer',
            requiredSkills: [skills[9], skills[10], skills[14]],
            minCommitment: 'High',
            filled: true,
            filledByUserId: 'user5',
          ),
          RoleSlot(
            id: 'slot7',
            title: 'Backend Developer',
            requiredSkills: [skills[2], skills[3]],
            minCommitment: 'Medium',
            filled: false,
          ),
          RoleSlot(
            id: 'slot8',
            title: 'Frontend Developer',
            requiredSkills: [skills[0]],
            minCommitment: 'Medium',
            filled: false,
          ),
        ],
        members: [
          TeamMember(
            user: users[4],
            roleId: 'slot6',
            matchPercentage: 95.0,
            status: 'accepted',
          ),
        ],
      ),
    ];
  }
}
