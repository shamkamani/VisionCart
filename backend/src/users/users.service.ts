import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { User } from './entities/user.entity';
import { UpdateUserDto } from './Dto/UpdateUserDto';

@Injectable()
export class UsersService {
  constructor(
    @InjectRepository(User)
    private userRepository: Repository<User>,
  ) {}

  // CREATE USER
  async createUser(userData: Partial<User>): Promise<User> {
    const user = this.userRepository.create(userData);
    return await this.userRepository.save(user);
  }

  // FIND ALL
  findAll() {
    return this.userRepository.find();
  }

  // FIND ONE
  async findOne(id: number) {
    const user = await this.userRepository.findOne({ where: { id } });
    if (!user) throw new NotFoundException(`User with ID ${id} not found`);
    return user;
  }

  // FIND BY EMAIL
    // FIND BY EMAIL
  findByEmail(email: string) {
    return this.userRepository.findOne({
      where: { email },
      select: {
        id: true,
        email: true,
        password: true,
        firstName: true,
        lastName: true,
        phone: true,
        profilePic: true,
        status: true,
        isVerified: true,
      },
    });
  }

  // UPDATE USER
  async update(id: number, updateUserDto: UpdateUserDto) {
    await this.userRepository.update(id, updateUserDto);
    return { message: 'User updated successfully' };
  }

  // UPDATE STATUS
  async updateStatus(userId: number, newStatus: string) {
    const user = await this.userRepository.findOne({ where: { id: userId } });
    if (!user) throw new NotFoundException('User not found');
    user.status = newStatus;
    return await this.userRepository.save(user);
  }

  // DELETE USER
  remove(id: number) {
    return this.userRepository.delete(id);
  }
}