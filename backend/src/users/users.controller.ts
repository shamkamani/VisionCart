import {
  Controller,
  Get,
  Post,
  Body,
  Patch,
  Param,
  Delete,
  BadRequestException,
} from '@nestjs/common';
import { UsersService } from './users.service';
import { CreateUserDto } from './Dto/CreateUserDto';
import { UpdateUserDto } from './Dto/UpdateUserDto';
import { User } from './entities/user.entity';
import * as bcrypt from 'bcryptjs';

@Controller('user')
export class UsersController {
  constructor(private readonly usersService: UsersService) {}

  // CREATE USER
  @Post('/create')
  async create(@Body() createUserDto: CreateUserDto) {
    const emailRegex = /^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$/;
    if (!emailRegex.test(createUserDto.email)) {
      throw new BadRequestException('Invalid email format');
    }

    if (createUserDto.phone) {
      const phoneRegex = /^03\d{9}$/;
      if (!phoneRegex.test(createUserDto.phone)) {
        throw new BadRequestException('Invalid phone number (must be 03XXXXXXXXX)');
      }
    }

    const passwordRegex = /^(?=.*[A-Z])(?=.*[a-z])(?=.*\d)(?=.*[@$!%*?&#]).{8,}$/;
    if (!passwordRegex.test(createUserDto.password)) {
      throw new BadRequestException(
        'Weak password: use uppercase, lowercase, number, special char',
      );
    }

    const existEmail = await this.usersService.findByEmail(createUserDto.email);
    if (existEmail) {
      throw new BadRequestException('Email already exists');
    }

    const hashedPassword = await bcrypt.hash(createUserDto.password, 10);

    const user = new User();
    user.firstName = createUserDto.firstName;
    user.lastName = createUserDto.lastName;
    user.phone = createUserDto.phone;
    user.email = createUserDto.email;
    user.password = hashedPassword;

    return this.usersService.createUser(user);
  }

  // GET ALL USERS
  @Get()
  findAll() {
    return this.usersService.findAll();
  }

  // GET ONE USER
  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.usersService.findOne(+id);
  }

  // CHECK EMAIL
  @Post('/checkEmail')
  async findByEmail(@Body('email') email: string) {
    const user = await this.usersService.findByEmail(email);

    if (user) {
      return { status: 200, message: 'User Found', user };
    }

    return { status: 404, message: 'User not found' };
  }

  // RESET PASSWORD
  @Patch('/resetPassword/:id')
  async updatePassword(
    @Param('id') id: number,
    @Body() updateUserDto: UpdateUserDto,
  ) {
    if (updateUserDto.password) {
      updateUserDto.password = await bcrypt.hash(updateUserDto.password, 10);
    }
    return this.usersService.update(+id, updateUserDto);
  }

  // UPDATE USER
  @Patch(':id')
  updateUser(@Param('id') id: string, @Body() updateUserDto: UpdateUserDto) {
    return this.usersService.update(+id, updateUserDto);
  }

  // DELETE USER
  @Delete(':id')
  remove(@Param('id') id: string) {
    return this.usersService.remove(+id);
  }
}